/// Configuration options for the vertical carousel.
///
/// This file contains [CarouselConfig], a single source of truth for optional
/// behavior and visual tuning. A config object keeps the widget constructor
/// stable over time and supports backward-compatible extension.

import 'package:flutter/animation.dart';

/// Configuration class for customizing carousel behavior and animation.
class CarouselConfig {
  /// Height of each card in logical pixels.
  final double cardHeight;

  /// Vertical offset per stacked card.
  final double stackOffset;

  /// Scale reduction per stacked depth.
  final double scaleDecrement;

  /// Padding between cards in the active area.
  final double cardPadding;

  /// Curve used for snap and programmatic animations.
  final Curve animationCurve;

  /// Enables stack rendering for cards below the active card.
  final bool enableStacking;

  /// Enables timer-based auto-scroll.
  final bool autoScrollEnabled;

  /// Maximum cards to render at once (culling window).
  ///
  /// Recommended range is 2-6. The widget enforces a minimum of 2.
  final int visibleCardCount;

  /// Fraction threshold used by snap logic.
  ///
  /// Example: `0.5` means crossing 50% progresses to the next card.
  final double snapThreshold;

  /// Drag update debounce interval.
  ///
  /// Small non-zero values can reduce over-scheduling on low-end devices.
  final Duration dragDebounce;

  /// Creates a [CarouselConfig] with sensible defaults.
  const CarouselConfig({
    this.cardHeight = 128.0,
    this.stackOffset = 25.0,
    this.scaleDecrement = 0.05,
    this.cardPadding = 2.0,
    this.animationCurve = Curves.easeOut,
    this.enableStacking = true,
    this.autoScrollEnabled = false,
    this.visibleCardCount = 4,
    this.snapThreshold = 0.5,
    this.dragDebounce = Duration.zero,
  });

  /// Returns a modified configuration copy.
  CarouselConfig copyWith({
    double? cardHeight,
    double? stackOffset,
    double? scaleDecrement,
    double? cardPadding,
    Curve? animationCurve,
    bool? enableStacking,
    bool? autoScrollEnabled,
    int? visibleCardCount,
    double? snapThreshold,
    Duration? dragDebounce,
  }) {
    return CarouselConfig(
      cardHeight: cardHeight ?? this.cardHeight,
      stackOffset: stackOffset ?? this.stackOffset,
      scaleDecrement: scaleDecrement ?? this.scaleDecrement,
      cardPadding: cardPadding ?? this.cardPadding,
      animationCurve: animationCurve ?? this.animationCurve,
      enableStacking: enableStacking ?? this.enableStacking,
      autoScrollEnabled: autoScrollEnabled ?? this.autoScrollEnabled,
      visibleCardCount: visibleCardCount ?? this.visibleCardCount,
      snapThreshold: snapThreshold ?? this.snapThreshold,
      dragDebounce: dragDebounce ?? this.dragDebounce,
    );
  }

  @override
  String toString() =>
      'CarouselConfig(cardHeight: $cardHeight, stackOffset: $stackOffset, '
      'scaleDecrement: $scaleDecrement, cardPadding: $cardPadding, '
      'animationCurve: $animationCurve, enableStacking: $enableStacking, '
      'autoScrollEnabled: $autoScrollEnabled, visibleCardCount: '
      '$visibleCardCount, snapThreshold: $snapThreshold, dragDebounce: '
      '$dragDebounce)';
}
