/// Type definitions for carousel item building.
///
/// This file contains the typedef for the builder function that users implement
/// to create custom carousel items.

import 'package:flutter/widgets.dart';

import 'carousel_item_properties.dart';

/// Signature for building a carousel item.
///
/// Parameters:
/// - [context]: The build context.
/// - [data]: The data object from `items` (type `T`).
/// - [properties]: Calculated carousel properties for this item.
/// - [index]: The index of this item in the original list.
typedef CarouselItemBuilder<T> = Widget Function(
  BuildContext context,
  T data,
  CarouselItemProperties properties,
  int index,
);
