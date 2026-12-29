import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/models.dart';
import '../../core/theme/oncue_theme.dart';

class ComposerFocusNode extends FocusNode {}

class _CardNode extends FocusNode {
  _CardNode() : super(skipTraversal: true);
  late TaskCard task;
}

/// Navigate only mounted cards, preserving the current filter and day span.
/// Normal tab traversal stays on the card's own buttons.
class ScheduleFocus extends StatefulWidget {
  const ScheduleFocus({
    super.key,
    required this.task,
    required this.onOpen,
    required this.child,
  });
  final TaskCard task;
  final VoidCallback onOpen;
  final Widget child;

  static TaskCard? get selected {
    final node = FocusManager.instance.primaryFocus;
    return node is _CardNode ? node.task : null;
  }

  static bool navigate({bool composer = false, bool reverse = false}) {
    final nodes = FocusManager.instance.rootScope.descendants
        .where(
          (n) =>
              (composer ? n is ComposerFocusNode : n is _CardNode) &&
              n.canRequestFocus &&
              n.context?.mounted == true,
        )
        .toList();
    if (nodes.isEmpty) return false;
    if (!composer) {
      nodes.sort((a, b) {
        final delta = a.rect.top.compareTo(b.rect.top);
        return delta == 0 ? a.rect.left.compareTo(b.rect.left) : delta;
      });
      final seenTaskIds = <String>{};
      final deduped = <FocusNode>[];
      for (final n in nodes) {
        final tid = (n as _CardNode).task.taskId;
        if (seenTaskIds.add(tid)) {
          deduped.add(n);
        } else if (n.hasFocus && deduped.isNotEmpty) {
          final existingIdx = deduped.indexWhere(
            (e) => (e as _CardNode).task.taskId == tid,
          );
          if (existingIdx >= 0) deduped[existingIdx] = n;
        }
      }
      nodes
        ..clear()
        ..addAll(deduped);
    }
    final current = nodes.indexWhere((n) => n.hasFocus);
    final index = current < 0
        ? (reverse ? nodes.length - 1 : 0)
        : (current + (reverse ? -1 : 1)).clamp(0, nodes.length - 1);
    final node = nodes[index];
    node.requestFocus();
    Scrollable.ensureVisible(
      node.context!,
      alignment: composer ? 0 : 0.4,
      duration: const Duration(milliseconds: 140),
    );
    return true;
  }

  @override
  State<ScheduleFocus> createState() => _ScheduleFocusState();
}

class _ScheduleFocusState extends State<ScheduleFocus> {
  final _node = _CardNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!OnCueTextStyles.isDesktop) return widget.child;
    _node.task = widget.task;
    return Focus(
      focusNode: _node,
      onKeyEvent: (node, event) {
        if (node.hasPrimaryFocus &&
            event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onOpen();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Builder(
        builder: (context) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Focus.of(context).hasPrimaryFocus
                ? Border.all(color: context.oncueColors.brand, width: 1.5)
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
