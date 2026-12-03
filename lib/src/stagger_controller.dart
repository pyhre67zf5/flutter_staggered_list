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

  void _attach(VoidCallback replay) => _replay = replay;

  void _detach(VoidCallback replay) {
    if (_replay == replay) {
      _replay = null;
    }
  }
}
