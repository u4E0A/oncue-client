import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/routing/deep_link_handler.dart';
import 'package:oncue_client/core/storage/app_database.dart';
import 'package:oncue_client/core/utils/text_width.dart';
import 'package:oncue_client/features/schedule/composer_commands.dart';
import 'package:oncue_client/l10n/generated/app_localizations_en.dart';

void main() {
  test('parseOnCueDeepLink supports organizations and web query params', () {
    final orgLink = parseOnCueDeepLink(Uri.parse('oncue://organizations'));
    expect(orgLink, isA<RouteDeepLink>());
    expect((orgLink! as RouteDeepLink).routePath, '/organizations');

    final taskLink = parseOnCueDeepLink(
      Uri.parse('https://oncue.example/?task=tsk_42'),
    );
    expect(taskLink, isA<RouteDeepLink>());
    expect((taskLink! as RouteDeepLink).routePath, '/tasks/tsk_42');

    final billingLink =
        parseOnCueDeepLink(
              Uri.parse(
                'https://oncue.example/?billing_order=ord_9&billing_result=ok',
              ),
            )
            as BillingResultDeepLink;
    expect(billingLink.orderId, 'ord_9');
    expect(billingLink.result, 'ok');

    final resetLink =
        parseOnCueDeepLink(
              Uri.parse('https://oncue.example/?reset_token=rt_123'),
            )
            as ResetPasswordDeepLink;
    expect(resetLink.token, 'rt_123');

    final schedLink =
        parseOnCueDeepLink(
              Uri.parse('https://oncue.example/?view=week&scope=sc_1&week=2'),
            )
            as ScheduleDeepLink;
    expect(schedLink.view, 'week');
    expect(schedLink.scopeId, 'sc_1');
    expect(schedLink.weekOffset, 2);
  });

  test('composer @member autocomplete skips emails and supports CJK prefix', () {
    final l10n = AppLocalizationsEn();
    const members = [
      ScopeMember(
        scopeId: 'sc_1',
        userId: 'u_alice',
        displayName: 'Alice',
        username: 'alice',
        status: MemberStatus.active,
      ),
    ];

    expect(
      computeComposerAutocomplete(
        text: 'mail alice@example',
        cursorOffset: 'mail alice@example'.length,
        scopeMembers: members,
        isPersonalScope: false,
        isComposing: false,
        l10n: l10n,
      ),
      isEmpty,
    );

    final hits = computeComposerAutocomplete(
      text: '请@Ali',
      cursorOffset: '请@Ali'.length,
      scopeMembers: members,
      isPersonalScope: false,
      isComposing: false,
      l10n: l10n,
    );
    expect(hits, hasLength(1));
  });

  test('visualWidth counts SMP emoji and CJK extension characters as 2', () {
    expect(visualWidth('🚀'), 2);
    expect(visualWidth('𠮷'), 2);
    expect(visualWidth('a🚀b'), 4);
  });

  test('updateCachedTaskIfPresent updates existing row and ignores missing id', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const orig = TaskCard(
      taskId: 't1',
      scopeId: 'sc_1',
      title: 'Before',
      assigneeId: 'u1',
      creatorId: 'u1',
      state: TaskState.ready,
      timeMode: TimeMode.tbd,
      version: 1,
    );
    await db.replaceMySchedule(
      'inst_a',
      const MyScheduleResponse(scheduledTasks: [orig]),
    );

    await db.updateCachedTaskIfPresent(
      'inst_a',
      orig.copyWith(title: 'After', version: 2),
    );
    final updated = await db.readTaskById('inst_a', 't1');
    expect(updated?.data.title, 'After');
    expect(updated?.data.version, 2);

    await db.updateCachedTaskIfPresent(
      'inst_a',
      orig.copyWith(taskId: 'missing', title: 'Ghost'),
    );
    expect(await db.readTaskById('inst_a', 'missing'), isNull);
  });
}
