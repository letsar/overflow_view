## 0.9.0
### Added
* Intrinsic sizes: an `OverflowView` can be used inside an `IntrinsicHeight` or an `IntrinsicWidth`, where it had a size of 0 before. With `OverflowView.flexible`, they do not take the overflow indicator into account, because its size is only known once it is built.
* Dry layout: an `OverflowView` can be used inside widgets which need the size of their children before the layout. `OverflowView.flexible` only supports it when all its children are displayed.

## 0.8.1
### Fixed
* Moving the focus with the keyboard no longer throws when some focusable children are hidden, and no longer goes to children which are not displayed.

### Changed
* The package no longer imports the deprecated `package:flutter/material.dart`.

## 0.8.0
### Added
* `maxCount` property, which can be used to force the overflow indicator to appear once a number of items is reached, even if sufficient space remains for more (https://github.com/letsar/overflow_view/pull/15).

### Changed
* New README, and a smaller package: the images are no longer published with it.

## 0.7.0
### Added
* [RTL support](https://github.com/letsar/overflow_view/issues/11): the children are laid out according to the ambient `Directionality`, which can be overridden with `textDirection`.

### Changed
* In a right-to-left `Directionality`, the children are now laid out from right to left, with the overflow indicator on the left. To keep the previous layout, set `textDirection: TextDirection.ltr`.

## 0.6.0
### Added
* [Wrapped items](https://github.com/letsar/overflow_view/issues/2): `maxRuns` and `runSpacing` display the children in several runs, with the overflow indicator at the end of the last one.

### Changed
* `OverflowView.flexible` no longer builds the overflow indicator when all the children fit, unless it has already been displayed.
* `OverflowView.flexible` only clips its children when they paint outside of it.

### Fixed
* `OverflowView.flexible` positions the overflow indicator with its final size when it changes with the number of hidden children.
* Children which exactly fill the available space are no longer hidden because of rounding errors.
* Switching from `OverflowView.flexible` to `OverflowView` no longer throws assertion errors when the overflow indicator is updated.

## 0.5.1
### Fixed
* [Hit test always returns false.](https://github.com/letsar/overflow_view/issues/10)

## 0.5.0
### Changed
* Update Flutter constraints.
* Update version of value_layout_builder.

### Fixed
* Flutter 3.32 breaking changes issue.

## 0.4.0
### Changed
* Update Flutter and Dart SDK constraints.
* Update dependencies.

## 0.3.1
### Changed
* Small formatting issues.

## 0.3.0
### Changed
* Add support for null-safety.
* Increase the minimum version of Flutter.
* Increase the minimum version of dart sdk.

## 0.2.2
### Fixed
* [Issue when rendering overflow indicator after having displayed it once.](https://github.com/letsar/overflow_view/issues/3)

## 0.2.1
### Changed
* The parameter `spacing` can be negative to achieve a stacked effect.

## 0.2.0
### Added
* An `OverflowView.flexible` constructor to let children determine their own size.

## 0.1.0
* Initial Open Source release.
