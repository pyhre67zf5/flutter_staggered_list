# flutter_staggered_list

A small Flutter package that plays a single entrance animation over a list:
each row fades in and slides up, offset by a fixed delay. Feeds, settings
drawers and onboarding checklists feel less abrupt without hand-writing a
controller per row.

One `AnimationController` drives every row through `Interval`s, so a list of
200 rows costs the same per-frame work as a list of two. Rows scrolled into
view after the animation finished render directly.

![Demo of the staggered entrance](doc/demo.gif)

> GIF placeholder: 320ms `easeOutCubic` rows with a 60ms stagger, then a
> replay triggered from the app bar.

## Install

Until the package is on pub.dev, depend on it by git:

```yaml
dependencies:
  flutter_staggered_list:
    git:
      url: https://github.com/pyhre67zf5/flutter_staggered_list.git
      ref: main
```

## Usage

```dart
import 'package:flutter_staggered_list/flutter_staggered_list.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final _list = StaggeredListController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.replay),
            onPressed: _list.replay,
          ),
        ],
      ),
      body: StaggeredList(
        controller: _list,
        itemCount: messages.length,
        itemBuilder: (context, index) => MessageTile(message: messages[index]),
      ),
    );
  }
}
```

`StaggeredList` owns its scroll view. Put it in a `Scaffold` body, an
`Expanded`, or a `SizedBox` with a bounded height; nesting it inside another
scrollable needs `shrinkWrap` and a `NeverScrollableScrollPhysics` upstream.

## API

| Member | Default | Notes |
| --- | --- | --- |
| `itemCount` | required | Number of rows. |
| `itemBuilder` | required | Builds row content; no animation applied. |
| `stagger` | 60ms | Delay between row starts. 40–90ms reads well. |
| `duration` | 320ms | One row's fade and slide. |
| `curve` | `Curves.easeOutCubic` | Per-row curve. |
| `offset` | `Offset(0, 0.08)` | Slide start, as a fraction of the row size. |
| `controller` | null | `StaggeredListController` handle for replays. |
| `onReplay` | null | Fires on mount and on every replay. |
| `padding`, `physics`, `scrollDirection` | null, null, vertical | Forwarded to the `ListView`. |

Total animation time is `duration + stagger * (itemCount - 1)`. A replay
restarts from zero, so keep the total near 600ms for long lists.

## Motion and accessibility

- Defaults follow Material's decelerate timings on purpose; keep durations at
  or under 400ms.
- When `MediaQueryData.disableAnimations` is true, rows render without any
  transition and `onReplay` still fires.
- `StaggeredListController.replay()` is a no-op while no list is attached, so
  calling it after dispose is safe.

## Platform notes

Pure Dart + framework code, no platform channels: iOS, Android, web, macOS,
Windows and Linux all behave the same. Web and desktop scrollbars are
unaffected because the widget only wraps row content. `Divider`s should be
part of the row widget, otherwise they stay still while content fades.

## Layout

```
lib/
  staggered_list.dart          StaggeredList and its state
  src/stagger_controller.dart  external replay handle
  src/staggered_item.dart      fade + slide wrapper per row
```

## Example

`example/` is a runnable transaction feed with a replay button and a stagger
slider:

```sh
cd example
flutter run
```

## License

MIT, copyright 2026 Amara Okafor.
