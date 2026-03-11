/// Contains the [CarouselItemProperties] data class.
///
/// This file defines the properties that the carousel calculates and passes
/// to each item widget. These properties enable the carousel to be completely
/// generic while still providing rich animation and positioning data.

/// Properties calculated by the carousel and passed to each item widget.
///
/// The carousel automatically calculates these properties based on the current
/// scroll position, animation state, and configuration. The itemBuilder function
/// receives these properties for each item, allowing complete control over
/// how items are rendered.
///
/// All numeric values are normalized (0.0-1.0 range or absolute pixel values)
/// and safe to use directly in transforms and opacity values.
class CarouselItemProperties {
  /// Scale factor for the item (0.85 - 1.0).
  ///
  /// The topmost card has scale = 1.0 (full size).
  /// Cards in the stack below get progressively smaller based on scaleDecrement.
  final double scale;

  /// Opacity of the item widget (0.0 - 1.0).
  ///
  /// This controls the visibility of the entire item.
  /// - 0.0 = completely transparent (off-screen or culled)
  /// - 1.0 = fully visible
  final double opacity;

  /// Content opacity specifically for stacked cards (0.0 - 1.0).
  ///
  /// This allows card chrome to stay visible while card content fades.
  final double contentOpacity;

  /// Vertical position offset in pixels from the top.
  ///
  /// This value is absolute and ready to use directly in a Positioned widget.
  final double translateY;

  /// Whether this card is part of the stacked area below the current card.
  final bool isStacked;

  /// Z-index (layer order) for stacking multiple cards.
  ///
  /// Higher values render above lower values.
  final double zIndex;

  /// Creates a [CarouselItemProperties] instance.
  const CarouselItemProperties({
    required this.scale,
    required this.opacity,
    required this.contentOpacity,
    required this.translateY,
    required this.isStacked,
    required this.zIndex,
  });

  /// Creates a modified copy.
  CarouselItemProperties copyWith({
    double? scale,
    double? opacity,
    double? contentOpacity,
    double? translateY,
    bool? isStacked,
    double? zIndex,
  }) {
    return CarouselItemProperties(
      scale: scale ?? this.scale,
      opacity: opacity ?? this.opacity,
      contentOpacity: contentOpacity ?? this.contentOpacity,
      translateY: translateY ?? this.translateY,
      isStacked: isStacked ?? this.isStacked,
      zIndex: zIndex ?? this.zIndex,
    );
  }

  @override
  String toString() =>
      'CarouselItemProperties(scale: $scale, opacity: $opacity, contentOpacity: '
      '$contentOpacity, translateY: $translateY, isStacked: $isStacked, '
      'zIndex: $zIndex)';
}
