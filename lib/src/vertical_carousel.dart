/// The main vertical carousel widget implementation.
///
/// This file contains the complete `VerticalCarousel` widget with:
/// - Generic type support `<T>` for any data type
/// - Custom drag-based scrolling with gesture detection
/// - Smooth snapping animation with configurable curves
/// - Optional auto-scroll with transition limits
/// - Stack effect for cards below the current card
/// - Performance optimizations (culling + repaint boundaries)
///
/// ## Algorithm overview (ASCII)
///
/// The carousel tracks a fractional index called `scrollPosition`:
///
/// ```text
/// 0.00 ----- 0.25 ----- 0.50 ----- 0.75 ----- 1.00
/// ^ active=0                               ^ active=1
/// ```
///
/// Each card computes:
/// - `relative = index - scrollPosition`
/// - `translateY`, `scale`, `opacity`, and `zIndex` from `relative`
///
/// ```text
/// relative < 0     : outgoing (above viewport)
/// 0 <= relative<=1 : active transition area
/// relative > 1     : stacked area (fan effect)
/// ```
///
/// This approach avoids storing per-card animation state and keeps updates
/// deterministic and cheap to compute each frame.

import 'dart:async';

import 'package:flutter/material.dart';

import 'carousel_config.dart';
import 'carousel_item_builder.dart';
import 'carousel_item_properties.dart';

/// A generic, high-performance vertical carousel widget.
class VerticalCarousel<T> extends StatefulWidget {
  /// List of source data items.
  final List<T> items;

  /// Builder callback used to render each item.
  final CarouselItemBuilder<T> itemBuilder;

  /// Optional behavior and visual configuration.
  final CarouselConfig config;

  /// Optional override for auto-scroll enablement.
  ///
  /// If null, [CarouselConfig.autoScrollEnabled] is used.
  final bool? autoScrollEnabled;

  /// Delay between auto-scroll transitions.
  final Duration autoScrollDelay;

  /// Duration for snap/programmatic animations.
  final Duration animationDuration;

  /// Maximum number of auto-scroll transitions.
  ///
  /// `null` means no count limit (still stops at list end).
  final int? autoScrollCount;

  /// Creates a [VerticalCarousel].
  const VerticalCarousel({
    required this.items,
    required this.itemBuilder,
    this.config = const CarouselConfig(),
    this.autoScrollEnabled,
    this.autoScrollDelay = const Duration(seconds: 3),
    this.animationDuration = const Duration(milliseconds: 400),
    this.autoScrollCount,
    super.key,
  });

  @override
  State<VerticalCarousel<T>> createState() => _VerticalCarouselState<T>();
}

class _VerticalCarouselState<T> extends State<VerticalCarousel<T>>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _curveAnimation;

  double _scrollPosition = 0.0;
  double _dragStartY = 0.0;
  double _dragStartScroll = 0.0;

  Timer? _autoScrollTimer;
  int _autoScrollTransitions = 0;

  DateTime? _lastDragUpdateAt;

  double _animationFrom = 0.0;
  double _animationTo = 0.0;

  VoidCallback? _animationTick;

  bool get _shouldAutoScroll =>
      widget.autoScrollEnabled ?? widget.config.autoScrollEnabled;

  double get _itemExtent =>
      widget.config.cardHeight + widget.config.cardPadding;

  int get _visibleCount => widget.config.visibleCardCount.clamp(2, 6);

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _startAutoScrollIfEnabled(resetCounter: true);
  }

  @override
  void didUpdateWidget(covariant VerticalCarousel<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    final maxIndex = (widget.items.length - 1).toDouble();
    if (_scrollPosition > maxIndex && maxIndex >= 0.0) {
      _scrollPosition = maxIndex;
    }

    if (oldWidget.animationDuration != widget.animationDuration ||
        oldWidget.config.animationCurve != widget.config.animationCurve) {
      _animationController.duration = widget.animationDuration;
      _curveAnimation = CurvedAnimation(
        parent: _animationController,
        curve: widget.config.animationCurve,
      );
    }

    if (oldWidget.autoScrollEnabled != widget.autoScrollEnabled ||
        oldWidget.config.autoScrollEnabled != widget.config.autoScrollEnabled ||
        oldWidget.autoScrollDelay != widget.autoScrollDelay ||
        oldWidget.autoScrollCount != widget.autoScrollCount ||
        oldWidget.items.length != widget.items.length) {
      _startAutoScrollIfEnabled(resetCounter: true);
    }
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _curveAnimation = CurvedAnimation(
      parent: _animationController,
      curve: widget.config.animationCurve,
    );
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    if (_animationTick != null) {
      _animationController.removeListener(_animationTick!);
    }
    _animationController.dispose();
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    _autoScrollTimer?.cancel();
    _animationController.stop();

    _dragStartY = details.globalPosition.dy;
    _dragStartScroll = _scrollPosition;
    _lastDragUpdateAt = null;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final debounce = widget.config.dragDebounce;
    if (debounce > Duration.zero) {
      final now = DateTime.now();
      if (_lastDragUpdateAt != null &&
          now.difference(_lastDragUpdateAt!) < debounce) {
        return;
      }
      _lastDragUpdateAt = now;
    }

    if (widget.items.length <= 1) {
      return;
    }

    final delta = _dragStartY - details.globalPosition.dy;
    final dragDelta = delta / _itemExtent;

    setState(() {
      _scrollPosition = (_dragStartScroll + dragDelta).clamp(
        0.0,
        (widget.items.length - 1).toDouble(),
      );
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (widget.items.isEmpty) {
      return;
    }

    final floor = _scrollPosition.floor();
    final fraction = _scrollPosition - floor;
    final velocity = details.primaryVelocity ?? 0.0;

    int target;
    if (velocity < -200) {
      target = floor + 1;
    } else if (velocity > 200) {
      target = floor;
    } else if (fraction >= widget.config.snapThreshold.clamp(0.0, 1.0)) {
      target = floor + 1;
    } else {
      target = floor;
    }

    target = target.clamp(0, widget.items.length - 1);
    _animateToIndex(target);
    _startAutoScrollIfEnabled(resetCounter: false);
  }

  void _animateToIndex(int targetIndex) {
    if (widget.items.isEmpty) {
      return;
    }

    final clampedTarget =
        targetIndex.clamp(0, widget.items.length - 1).toDouble();

    _animationFrom = _scrollPosition;
    _animationTo = clampedTarget;

    if (_animationFrom == _animationTo) {
      return;
    }

    if (_animationTick != null) {
      _animationController.removeListener(_animationTick!);
    }

    _animationTick = () {
      if (!mounted) {
        return;
      }
      setState(() {
        _scrollPosition = _animationFrom +
            ((_animationTo - _animationFrom) * _curveAnimation.value);
      });
    };

    _animationController
      ..addListener(_animationTick!)
      ..forward(from: 0.0);
  }

  void _startAutoScrollIfEnabled({required bool resetCounter}) {
    _autoScrollTimer?.cancel();

    if (resetCounter) {
      _autoScrollTransitions = 0;
    }

    if (!_shouldAutoScroll || widget.items.length <= 1) {
      return;
    }

    _autoScrollTimer = Timer.periodic(widget.autoScrollDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_animationController.isAnimating) {
        return;
      }

      final nextIndex = _scrollPosition.round() + 1;
      if (nextIndex >= widget.items.length) {
        timer.cancel();
        return;
      }

      _animateToIndex(nextIndex);
      _autoScrollTransitions += 1;

      if (widget.autoScrollCount != null &&
          _autoScrollTransitions >= widget.autoScrollCount!) {
        timer.cancel();
      }
    });
  }

  CarouselItemProperties _calculateProperties(int index) {
    final relative = index - _scrollPosition;

    // Non-stacking mode: cards below the active card are hidden to reduce
    // visual complexity and layout work.
    if (!widget.config.enableStacking && relative > 1.0) {
      return const CarouselItemProperties(
        scale: 1.0,
        opacity: 0.0,
        contentOpacity: 0.0,
        translateY: 0.0,
        isStacked: false,
        zIndex: -100,
      );
    }

    // Above viewport / outgoing region.
    if (relative < 0.0) {
      final opacity = (1 + relative).clamp(0.0, 1.0);
      return CarouselItemProperties(
        scale: 1.0,
        opacity: opacity,
        contentOpacity: opacity,
        translateY: relative * _itemExtent,
        isStacked: false,
        zIndex: 120 + relative,
      );
    }

    // Active transition band [0, 1].
    if (relative <= 1.0) {
      return CarouselItemProperties(
        scale: 1.0,
        opacity: 1.0,
        contentOpacity: 1.0,
        translateY: relative * _itemExtent,
        isStacked: false,
        zIndex: 100 - relative,
      );
    }

    // Stacked region (> 1). Each depth step gets extra offset and scale decay.
    final stackDepth = relative - 1.0;
    final scale = (1.0 - ((stackDepth + 1) * widget.config.scaleDecrement))
        .clamp(0.85, 1.0);

    return CarouselItemProperties(
      scale: scale,
      opacity: 1.0,
      contentOpacity: (1.0 - stackDepth).clamp(0.0, 1.0),
      translateY: _itemExtent + (stackDepth * widget.config.stackOffset),
      isStacked: true,
      zIndex: -stackDepth,
    );
  }

  List<int> _computeVisibleIndices() {
    if (widget.items.isEmpty) {
      return const <int>[];
    }

    // Windowed culling strategy:
    // - Keep a tight rendering budget.
    // - Include one outgoing card above + cards below for stack continuity.
    final base = _scrollPosition.floor();
    final start = (base - 1).clamp(0, widget.items.length - 1);
    final endExclusive = (start + _visibleCount).clamp(0, widget.items.length);

    final visible = <int>[];
    for (var i = start; i < endExclusive; i++) {
      visible.add(i);
    }

    visible.sort((a, b) {
      final aProps = _calculateProperties(a);
      final bProps = _calculateProperties(b);
      return aProps.zIndex.compareTo(bProps.zIndex);
    });

    return visible;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final visibleIndices = _computeVisibleIndices();

    // TODO(raghav): Add optional semantics labels for better accessibility.
    return GestureDetector(
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      child: SizedBox(
        width: double.infinity,
        height: widget.config.cardHeight +
            (_visibleCount * widget.config.stackOffset) +
            widget.config.cardPadding +
            48,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final index in visibleIndices) _buildCard(context, index),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, int index) {
    final properties = _calculateProperties(index);
    final relativeDepth = index - _scrollPosition;

    // Additional alpha gate keeps deep cards from painting unnecessarily.
    var gatedOpacity = properties.opacity;
    if (relativeDepth > 3.0) {
      gatedOpacity = 0.0;
    } else if (relativeDepth > 2.0) {
      final fade = (3.0 - relativeDepth).clamp(0.0, 1.0);
      gatedOpacity = properties.opacity * fade;
    }

    if (gatedOpacity <= 0.0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: properties.translateY,
      left: 0,
      right: 0,
      child: RepaintBoundary(
        child: Transform.scale(
          alignment: Alignment.topCenter,
          scale: properties.scale,
          child: Opacity(
            opacity: gatedOpacity,
            child: SizedBox(
              height: widget.config.cardHeight,
              child: widget.itemBuilder(
                context,
                widget.items[index],
                properties,
                index,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
