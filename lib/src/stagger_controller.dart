import 'package:flutter/foundation.dart';

/// Replays a [StaggeredList] from outside its widget tree.
///
/// Hold the instance in a state object or controller and dispose it with the
/// owner:
///
/// ```dart
/// final listController = StaggeredListController();
///
/// StaggeredList(controller: listController, ...)
///
/// listController.replay();
/// ```
class StaggeredListController {
  VoidCallback? _replay;

  /// Whether a [StaggeredList] is currently listening to this controller.
  bool get isAttached => _replay != null;

  /// Restarts the entrance animation. Does nothing while detached.
  void replay() => _replay?.call();

  /// Detaches the list. Call from the owner's `dispose`.
  void dispose() => _replay = null;

  /// Wires a list to this handle. Called by [StaggeredList] on mount.
  void attach(VoidCallback replay) => _replay = replay;

  /// Unwires a list. Called by [StaggeredList] on unmount.
  void detach(VoidCallback replay) {
    if (_replay == replay) {
      _replay = null;
    }
  }
}
