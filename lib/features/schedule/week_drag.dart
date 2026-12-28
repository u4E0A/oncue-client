import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/theme/oncue_theme.dart';

/// Mouse drag starts on press. Touch reserves swipes for the two scroll axes.
class WeekDragHandle extends StatefulWidget {
  const WeekDragHandle({
    super.key,
    required this.child,
    required this.onUpdate,
    required this.onEnd,
    this.canMove = true,
    this.canResize = true,
  });
  final Widget child;
  final void Function(Offset delta, bool resize) onUpdate;
  final ValueChanged<bool> onEnd;
  final bool canMove;
  final bool canResize;
  @override
  State<WeekDragHandle> createState() => _WeekDragHandleState();
}

class _WeekDragHandleState extends State<WeekDragHandle> {
  Offset? _origin;
  bool _resize = false;

  void _start(Offset origin, Offset local) {
    final isResizeHit =
        widget.canResize && local.dy >= context.size!.height - 10;
    if (!isResizeHit && !widget.canMove) {
      _origin = null;
      _resize = false;
      return;
    }
    _origin = origin;
    _resize = isResizeHit;
  }

  void _update(Offset current) {
    if (_origin != null) widget.onUpdate(current - _origin!, _resize);
  }

  void _end(bool commit) {
    if (_origin != null) widget.onEnd(commit);
    _origin = null;
  }

  @override
  Widget build(BuildContext context) {
    final desktop = OnCueTextStyles.isDesktop;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: desktop
          ? (d) => _start(d.globalPosition, d.localPosition)
          : null,
      onPanUpdate: desktop ? (d) => _update(d.globalPosition) : null,
      onPanEnd: desktop ? (_) => _end(true) : null,
      onPanCancel: desktop ? () => _end(false) : null,
      onLongPressStart: desktop
          ? null
          : (d) => _start(d.globalPosition, d.localPosition),
      onLongPressMoveUpdate: desktop ? null : (d) => _update(d.globalPosition),
      onLongPressEnd: desktop ? null : (_) => _end(true),
      onLongPressCancel: desktop ? null : () => _end(false),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (widget.canResize)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 10,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeUpDown,
                hitTestBehavior: HitTestBehavior.translucent,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Semantics(
                    label: context.l10n.weekGrip,
                    child: Container(
                      width: 20,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 1),
                      color: context.oncueColors.hairStrong,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
