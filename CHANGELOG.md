# Changelog

All notable changes to this project are documented in this file.

## [1.0.0] - 2026-02-28

### Added

- Initial production release of `vertical_carousel`
- Generic `VerticalCarousel<T>` widget with builder-based rendering
- `CarouselItemProperties` for computed rendering state
- `CarouselConfig` for behavior and visual customization
- Drag + snap interactions with configurable animation curve and duration
- Optional timer-based auto-scroll with count limit
- Rendering culling and `RepaintBoundary` optimization
- Multi-scenario example app in `example/lib/main.dart`
- Widget and unit tests for core behavior
- Comprehensive package documentation

## 1.0.1 - 2026-03-12

- Added GIF demos to README
- Improved documentation

## 1.0.2 - 2026-03-12

- Corrected GIF demos in README
- Improved documentation



### Known Limitations

- Vertical-only carousel in v1
- Auto-scroll stops at end of list (non-infinite)
- No custom per-item physics hooks yet
