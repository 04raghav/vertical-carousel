# VerticalCarousel

| Auto-Scroll                                                                                                 | Stacked Elements                                                                                                 |
| ----------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| ![Auto-Scroll Demo](https://raw.githubusercontent.com/04raghav/vertical-carousel/master/demo/demo_vid1.gif) | ![Stacked Elements Demo](https://raw.githubusercontent.com/04raghav/vertical-carousel/master/demo/demo_vid2.gif) |

A customizable, high-performance vertical carousel widget for Flutter.

`VerticalCarousel` is designed for production package reuse with a generic API, smooth drag interactions, optional auto-scroll, and stack/fan effects for cards below the active item.

## Feature Overview

- Generic API with `VerticalCarousel<T>` for any data model
- Builder-based rendering (`CarouselItemBuilder<T>`) for full UI control
- Calculated rendering data via `CarouselItemProperties`
- Smooth drag + snap interactions with configurable curves and durations
- Optional stack effect and configurable card geometry
- Optional auto-scroll with delay and transition count limit
- Culling strategy to keep rendering budget tight (default: 4 cards)
- `RepaintBoundary` + transform-based animations for efficient repaints

## Installation

Add this package to your `pubspec.yaml`:

```yaml
dependencies:
  vertical_carousel: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Basic Usage

```dart
import 'package:vertical_carousel/vertical_carousel.dart';

class SimpleCarousel extends StatelessWidget {
  const SimpleCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final items = ['Item 1', 'Item 2', 'Item 3'];

    return VerticalCarousel<String>(
      items: items,
      itemBuilder: (context, item, properties, index) {
        return Card(
          child: Center(
            child: Opacity(
              opacity: properties.contentOpacity,
              child: Text(item),
            ),
          ),
        );
      },
    );
  }
}
```

## Advanced Configuration

```dart
const config = CarouselConfig(
  cardHeight: 150,
  stackOffset: 18,
  scaleDecrement: 0.06,
  animationCurve: Curves.easeInOutCubic,
  visibleCardCount: 4,
  snapThreshold: 0.45,
  enableStacking: true,
);

VerticalCarousel<Product>(
  items: products,
  config: config,
  animationDuration: const Duration(milliseconds: 450),
  itemBuilder: (context, product, properties, index) {
    return ProductCard(product: product, dimmed: properties.isStacked);
  },
)
```

## Auto-Scroll Example

```dart
VerticalCarousel<String>(
  items: const ['A', 'B', 'C', 'D'],
  autoScrollEnabled: true,
  autoScrollDelay: const Duration(seconds: 2),
  autoScrollCount: 3,
  itemBuilder: (context, item, properties, index) {
    return Card(child: Center(child: Text(item)));
  },
)
```

## API Documentation

### `VerticalCarousel<T>`

Required:

- `items`: `List<T>`
- `itemBuilder`: `CarouselItemBuilder<T>`

Optional:

- `config`: `CarouselConfig` (default: `const CarouselConfig()`)
- `autoScrollEnabled`: `bool?`
- `autoScrollDelay`: `Duration`
- `animationDuration`: `Duration`
- `autoScrollCount`: `int?`

### `CarouselItemProperties`

Each visible item receives:

- `scale`
- `opacity`
- `contentOpacity`
- `translateY`
- `isStacked`
- `zIndex`

### `CarouselConfig`

Tunable parameters:

- `cardHeight`
- `stackOffset`
- `scaleDecrement`
- `cardPadding`
- `animationCurve`
- `enableStacking`
- `autoScrollEnabled`
- `visibleCardCount`
- `snapThreshold`
- `dragDebounce`

## Included Example Scenarios

In `example/lib/main.dart`:

- Simple list carousel
- Bills carousel
- Products carousel
- Image carousel
- Mixed content carousel

## Performance Notes

- Uses a culling window to render only a small subset of cards
- Uses `RepaintBoundary` per card to localize repaint costs
- Uses transform + opacity changes over structural tree changes
- Cleans up timers/listeners in lifecycle hooks
- Supports drag update debouncing via `CarouselConfig.dragDebounce`

## Known Limitations

- Vertical-only (no horizontal mode yet)
- Non-infinite: auto-scroll stops at the end of the list
- Advanced physics (spring/friction customization) is intentionally minimal in v1

## Contributing

Contributions are welcome.

1. Fork and create a feature branch
2. Add or update tests
3. Keep public APIs documented
4. Run formatting/lints/tests before opening a PR

## License

MIT License. See [LICENSE](LICENSE).
