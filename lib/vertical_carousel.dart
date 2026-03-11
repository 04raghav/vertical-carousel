/// A customizable, high-performance vertical carousel widget package.
///
/// This library exports all public APIs for the VerticalCarousel widget.
///
/// Example usage:
/// ```dart
/// VerticalCarousel<String>(
///   items: ['Item 1', 'Item 2', 'Item 3'],
///   itemBuilder: (context, item, properties, index) {
///     return Card(child: Text(item));
///   },
/// )
/// ```
library vertical_carousel;

export 'src/carousel_config.dart';
export 'src/carousel_item_builder.dart';
export 'src/carousel_item_properties.dart';
export 'src/vertical_carousel.dart';
