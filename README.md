# overflow_view

![Avatars and tags replaced by a counter when space runs out][banner]

[![Pub version](https://img.shields.io/pub/v/overflow_view?color=2A9D8F)][pub] [![Likes](https://img.shields.io/pub/likes/overflow_view?color=2A9D8F)][pub] [![Downloads](https://img.shields.io/pub/dm/overflow_view?color=2A9D8F)][pub] [![Sponsor](https://img.shields.io/badge/sponsor-%E2%9D%A4-E76F51)][sponsor]

**Show as many children as possible, and an indicator for the rest.** Perfect for avatars, tags, breadcrumbs and toolbars.

- **Counts for you**: your builder receives the number of hidden children.
- **One line or several**, horizontally or vertically.
- **Overlapping children**, with a negative spacing.
- **An optional maximum**, even when there is room for more.
- **Right-to-left** support.

## Installation

```shell
flutter pub add overflow_view
```

## Quick start

```dart
OverflowView(
  spacing: 4,
  children: [
    for (final user in users) CircleAvatar(child: Text(user.initials)),
  ],
  builder: (context, remaining) => CircleAvatar(child: Text('+$remaining')),
)
```

The `builder` is only shown when some children are hidden. It can return any widget: a counter, a menu button, a thumbnail of the hidden items...

## Pick the right constructor

| Constructor | Size of the children | Use it for |
| --- | --- | --- |
| `OverflowView` | All the same as the first one. Faster. | Avatars, thumbnails |
| `OverflowView.flexible` | Each child has its own. | Tags, menus, breadcrumbs |

## Recipes

### Overlapping avatars, five at most

```dart
OverflowView(
  spacing: -12,
  maxCount: 5,
  children: [
    for (final user in users) CircleAvatar(child: Text(user.initials)),
  ],
  builder: (context, remaining) => CircleAvatar(child: Text('+$remaining')),
)
```

### Tags on two lines

With `maxRuns`, the children wrap like in a `Wrap`, and the indicator is at the end of the last line:

```dart
OverflowView.flexible(
  maxRuns: 2,
  spacing: 8,
  runSpacing: 8,
  children: [for (final tag in tags) Chip(label: Text(tag))],
  builder: (context, remaining) => Chip(label: Text('+$remaining')),
)
```

### Hide the first children instead of the last ones

For a breadcrumb, you want to keep the last items. Reverse both the children and the text direction:

```dart
// In a left-to-right context.
Align(
  alignment: Alignment.centerLeft,
  child: OverflowView.flexible(
    textDirection: TextDirection.rtl,
    children: [for (final item in path.reversed) Text(item)],
    // The hidden items are the first `remaining` ones.
    builder: (context, remaining) => const Text('...'),
  ),
)
```

The items keep their order from left to right, and the indicator is on the left. `textDirection` only changes how the children are placed: their own text is not affected. In a right-to-left context, use `TextDirection.ltr` and `Alignment.centerRight`.

The `Align` lets the `OverflowView` be as wide as its children. If it is forced to be wider, they are aligned to its right edge.

### Next to something as tall as it

An `OverflowView` works inside an `IntrinsicHeight`, to stretch a divider for example:

```dart
IntrinsicHeight(
  child: Row(
    children: [
      Expanded(child: OverflowView(children: avatars, builder: buildCounter)),
      const VerticalDivider(),
      const Text('Team'),
    ],
  ),
)
```

With `OverflowView.flexible`, the size of the indicator is not taken into account there. If it is larger than the children, give the `OverflowView` a size instead.

## Parameters

| Parameter | Default | What it does |
| --- | --- | --- |
| `direction` | `Axis.horizontal` | Direction of the children. |
| `spacing` | `0` | Space between the children. Negative to overlap them. |
| `maxRuns` | `1` | Maximum number of lines (or columns). |
| `runSpacing` | `0` | Space between the lines. |
| `maxCount` | none | Maximum number of visible children, even if there is room. |
| `textDirection` | ambient | Direction in which the children are placed. |

See the [API reference][api] and the [example app][example] for more.

## Support this package

I'm [Romain](https://github.com/letsar), and I maintain this package in my free time. If it saves time for you or your company, you can [sponsor me on GitHub][sponsor] or [buy me a coffee][coffee]. It gives me more time to answer issues, review pull requests and keep up with new Flutter versions.

You may also like my other packages: [in_motion](https://pub.dev/packages/in_motion) (automatic layout animations), [flutter_slidable](https://pub.dev/packages/flutter_slidable) (swipe actions for list items), [flutter_staggered_grid_view](https://pub.dev/packages/flutter_staggered_grid_view) (masonry, quilted and other grids), [flutter_sticky_header](https://pub.dev/packages/flutter_sticky_header) (sticky headers for slivers), [gap](https://pub.dev/packages/gap) (space between widgets).

## Contributing

Found a bug or missing a feature? [Open an issue][issues]. [Pull requests][pulls] are welcome too. The [changelog][changelog] lists what is new in each version.

<!-- Links -->
[banner]: https://raw.githubusercontent.com/letsar/overflow_view/assets/banner.gif
[pub]: https://pub.dev/packages/overflow_view
[api]: https://pub.dev/documentation/overflow_view/latest/
[example]: https://github.com/letsar/overflow_view/tree/master/example
[changelog]: https://github.com/letsar/overflow_view/blob/master/CHANGELOG.md
[issues]: https://github.com/letsar/overflow_view/issues
[pulls]: https://github.com/letsar/overflow_view/pulls
[sponsor]: https://github.com/sponsors/letsar
[coffee]: https://www.buymeacoffee.com/romainrastel
