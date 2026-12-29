import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_api_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/inbox/negotiation_card.dart';
import 'package:oncue_client/features/inbox/slot_request_card.dart';

import '../../helpers/localized_test_app.dart';

const _task = TaskCard(
  taskId: 'task',
  scopeId: 'team',
  creatorId: 'a',
  assigneeId: 'b',
  state: TaskState.pendingConfirm,
  title: '准备汇报',
  missingSlots: [MissingSlot(slotId: 'date', label: '日期', requested: true)],
);
const _negotiation = TaskNegotiationItem(
  negotiationId: 'n1',
  taskId: 'task',
  scopeId: 'team',
  initiatorId: 'a',
  recipientId: 'b',
  kind: TaskNegotiationKind.counterProposal,
  status: TaskNegotiationStatus.open,
  stance: TaskNegotiationStance.requestReassign,
  proposedChanges: TaskNegotiationProposedChanges(
    suggestedAssigneeId: 'left-team',
  ),
);

class _InboxApi extends Fake implements OnCueApiClient {
  final requests = <String?>[];
  final done = Completer<void>();
  @override
  Future<({TaskNegotiationItem negotiation, TaskCard task})>
  resolveTaskNegotiation(
    String taskId,
    String negotiationId, {
    required TaskNegotiationLeaderDecision decision,
    String? reply,
    String? assigneeId,
    DateTime? dueAt,
    bool clearDueAt = false,
    int? durationMinutes,
    TimeMode? timeMode,
    DateTime? flexWindowEnd,
    bool clearFlexWindowEnd = false,
    String? deliverable,
    List<String>? checklist,
  }) async {
    requests.add(assigneeId);
    await done.future;
    return (negotiation: _negotiation, task: _task);
  }
}

void main() {
  testWidgets(
    'reassignment sends the visible candidate once after a roster change',
    (tester) async {
      final api = _InboxApi();
      Widget host(List<String> roster) => ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(api)],
        child: buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: Scaffold(
            body: NegotiationCard(
              negotiation: _negotiation,
              scopeName: '设计',
              isReadOnly: false,
              members: roster
                  .map(
                    (id) => ScopeMember(
                      scopeId: 'team',
                      userId: id,
                      displayName: id,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(['a', 'b', 'c']));
      final dropdown = find.byType(DropdownButton<String>);
      expect(tester.widget<DropdownButton<String>>(dropdown).value, 'b');
      tester.widget<DropdownButton<String>>(dropdown).onChanged!('c');
      await tester.pump();
      expect(tester.widget<DropdownButton<String>>(dropdown).value, 'c');
      await tester.pumpWidget(host(['a', 'b']));
      expect(tester.widget<DropdownButton<String>>(dropdown).value, 'b');
      await tester.tap(find.text('确认改派'));
      await tester.tap(find.text('确认改派'));
      expect(api.requests, ['b']);
      api.done.complete();
      await tester.pumpAndSettle();
      expect(find.text('协商结果已处理'), findsOneWidget);
    },
  );
  testWidgets('offline inbox allows reading but no reassignments or edits', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildLocalizedTestApp(
          theme: OnCueTheme.light(),
          home: const Scaffold(
            body: Column(
              children: [
                NegotiationCard(
                  negotiation: _negotiation,
                  scopeName: '设计',
                  members: [
                    ScopeMember(scopeId: 'team', userId: 'b', displayName: '乙'),
                  ],
                  isReadOnly: true,
                ),
                SlotRequestCard(task: _task, isReadOnly: true),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('确认改派'), findsNothing);
    expect(find.text('提交'), findsNothing);
    expect(find.text('日期'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });
}
