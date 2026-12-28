import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oncue_client/core/models/models.dart';
import 'package:oncue_client/core/network/oncue_http_client.dart';
import 'package:oncue_client/core/providers/core_providers.dart';
import 'package:oncue_client/core/theme/oncue_theme.dart';
import 'package:oncue_client/features/auth/auth_controller.dart';
import 'package:oncue_client/features/schedule/overdue_actions.dart';
import 'package:oncue_client/features/schedule/quick_create_task_sheet.dart';
import 'package:oncue_client/features/schedule/schedule_focus.dart';
import 'package:oncue_client/features/schedule/task_time_menu.dart';
import 'package:oncue_client/features/schedule/week_drag.dart';
import 'package:oncue_client/features/schedule/week_grid_view.dart';
import 'package:oncue_client/features/task_detail/task_attachments_section.dart';
import 'package:oncue_client/features/task_detail/task_negotiate_dialog.dart';

import '../../helpers/localized_test_app.dart';

const _user = User(
  userId: 'u1',
  username: 'alice',
  displayName: '林晓',
  isInstanceAdmin: true,
  personalScopeId: 'personal/u1',
  preferences: UserPreferences(),
);
const _scope = Scope(scopeId: 'team', name: '设计组', liaisonUserId: 'u1');
const _member = ScopeMember(scopeId: 'team', userId: 'u2', displayName: '李明');

class _Auth extends AuthController {
  _Auth(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
  @override
  Future<void> refreshCapabilitiesOnly() async {}
}

const _task = TaskCard(
  taskId: 'task',
  scopeId: 'team',
  assigneeId: 'u1',
  creatorId: 'u2',
  title: '确认下周的交付范围',
  state: TaskState.ready,
  version: 3,
);
const _draft = {
  'title': '整理交付清单',
  'checklist': ['核对设计稿'],
  'duration_minutes': 75,
  'time_mode': 'EXACT',
  'due_at': '2026-12-28T01:30:00Z',
  'assignee_id': 'u2',
  'assignee_name': '李明',
  'deliverable': '交付清单',
};
const _proposal = {
  'raw_message': '希望先完成内容评审',
  'stance': 'PROPOSE_CHANGES',
  'summary_for_recipient': '先评审，再交付',
  'proposed_changes': {
    'checklist': ['确认文案', '内容评审'],
    'duration_minutes': 75,
    'time_mode': 'FLEXIBLE',
    'deliverable': '评审意见',
  },
};

final class _File extends PlatformFile {
  _File(this.name);
  @override
  final String name;
  @override
  Uri get uri => Uri.file(name);
  @override
  Never get xFile => throw UnsupportedError('Use in-memory test data');
  @override
  int lengthSync() => 1;
  @override
  Future<int> length() async => 1;
  @override
  Future<Uint8List> readAsBytes() async => Uint8List.fromList([1]);
  @override
  Stream<Uint8List> readAsByteStream() => Stream.fromFuture(readAsBytes());
}

class _Picker extends FilePickerPlatform {
  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => [_File('first.txt'), _File('second.txt')];
}

class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool blocked = false;
  int version = 3;
  Duration parseDelay = Duration.zero;
  String? failTask;
  late final http = OnCueHttpClient(
    baseUrl: 'https://example.com',
    tokenProvider: () async => 'tok',
    dioOverride: Dio()..httpClientAdapter = this,
  );
  ResponseBody json(Map<String, dynamic> body) => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(o);
    final p = o.path;
    if (o.method == 'PATCH' && p.endsWith('/$failTask')) {
      return ResponseBody.fromString(
        '{"code":"STALE_VERSION"}',
        409,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (p.endsWith('/scopes/team/suggestions')) {
      return json({
        'assignee_free_slots': [
          {
            'start_at': '2026-12-28T01:30:00Z',
            'end_at': '2026-12-28T02:30:00Z',
          },
        ],
        'member_loads': [
          {'user_id': 'u1', 'display_name': '林晓', 'active_count': 2},
          {'user_id': 'u2', 'display_name': '李明', 'active_count': 3},
        ],
        'task_suggestions': [_draft],
      });
    }
    if (p.endsWith('/scopes/team/suggestions/ai')) {
      return json({
        'items': [
          {..._draft, 'title': '检查交付版本'},
        ],
      });
    }
    if (p.endsWith('/negotiations/suggestions')) {
      return json({
        'negotiation_presets': [
          {..._proposal, 'label': '调整交付', 'suggestion_id': 's1'},
        ],
      });
    }
    if (p.endsWith('/negotiations/suggestions/ai')) {
      return json({
        'items': [
          {
            ..._proposal,
            'label': '只评审内容',
            'source': 'llm',
            'suggestion_id': 's2',
          },
        ],
      });
    }
    if (p.endsWith('/attachments') && o.method == 'POST') {
      final name = (o.data as FormData).files.single.value.filename!;
      return json({
        'attachment': {
          'attachment_id': name,
          'task_id': 'task',
          'scope_id': 'team',
          'uploader_id': 'u1',
          'filename': name,
          'content_type': 'text/plain',
          'size_bytes': 1,
          'sha256': 'test',
          'download_url': '/attachments/$name',
        },
      });
    }
    if (p.endsWith('/negotiations/parse')) {
      if (parseDelay != Duration.zero) {
        await Future<void>.delayed(parseDelay);
      }
      return json({
        ..._proposal,
        'parse_source': 'llm',
        'raw_message': o.data['message'],
      });
    }
    if (p.endsWith('/negotiations')) {
      return json({
        'negotiation': {
          ..._proposal,
          'negotiation_id': 'new',
          'task_id': 'task',
          'scope_id': 'team',
          'initiator_id': 'u1',
          'recipient_id': 'u2',
          'kind': 'counter_proposal',
          'status': 'OPEN',
        },
      });
    }
    if (p.endsWith('/ripple-preview')) {
      return json({
        'task_id': 'task',
        ...o.data as Map,
        'has_hard_conflict': blocked,
      });
    }
    if (p.endsWith('/tasks') || o.method == 'PATCH') {
      return json({
        'task': {..._task.toJson(), 'version': ++version, ...o.data as Map},
      });
    }
    return json({});
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _pump(
  WidgetTester tester,
  _Server server,
  Widget body, {
  double width = 1280,
  bool ai = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 860);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _Auth(
            AuthState(
              status: AuthStatus.authenticated,
              user: _user,
              capabilities: Capabilities(
                apiVersion: 'v1',
                serverVersion: '0.3.3',
                llmConfigured: ai,
              ),
            ),
          ),
        ),
        httpClientProvider.overrideWithValue(server.http),
      ],
      child: buildLocalizedTestApp(
        theme: OnCueTheme.light(),
        home: Scaffold(body: body),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _create = QuickCreateTaskSheet(
  withSuggestions: true,
  scopes: [_scope],
  membersByScope: {
    'team': [
      ScopeMember(scopeId: 'team', userId: 'u1', displayName: '林晓'),
      _member,
    ],
  },
  currentUserId: 'u1',
  initialTitle: '确认交付',
);
const _neg = TaskNegotiateDialog(
  task: _task,
  scopeMembers: [_member],
  currentUserId: 'u1',
);
Widget _open(bool create) => Builder(
  builder: (context) => TextButton(
    onPressed: () {
      if (create) {
        showQuickCreate(context, _create);
      } else {
        showDialog<void>(context: context, builder: (_) => _neg);
      }
    },
    child: const Text('open'),
  ),
);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  setUpAll(ensureTestDateFormatting);
  testWidgets('Multiple attachments upload sequentially and refresh the list', (
    tester,
  ) async {
    final original = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = original);
    FilePickerPlatform.instance = _Picker();
    final server = _Server();
    await _pump(
      tester,
      server,
      const TaskAttachmentsSection(
        revision: (taskId: 'task', version: 3),
        isReadOnly: false,
      ),
    );
    await _tap(tester, _key('task-upload-attachment-btn'));
    expect(server.requests.map((o) => o.method), [
      'GET',
      'POST',
      'POST',
      'GET',
    ]);
    expect(
      server.requests
          .where((o) => o.method == 'POST')
          .map((o) => (o.data as FormData).files.single.value.filename),
      ['first.txt', 'second.txt'],
    );
  });
  testWidgets(
    'A delayed AI response cannot replace edits made during parsing',
    (tester) async {
      final server = _Server()..parseDelay = const Duration(seconds: 3);
      await _pump(tester, server, _open(false), width: 390);
      await _tap(tester, find.text('open'));
      final field = _key('negotiate-raw-input');
      await tester.enterText(field, '先评审');
      await tester.ensureVisible(_key('parse-negotiation'));
      await tester.tap(_key('parse-negotiation'));
      await tester.pump();
      await tester.enterText(field, '更新后的说明');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('更新后的说明'), findsOneWidget);
      expect(find.text('先评审，再交付'), findsNothing);
      expect(find.textContaining('请重新解析'), findsOneWidget);
    },
  );

  testWidgets(
    'Batch move and undo use the returned versions and skip failed items',
    (tester) async {
      final server = _Server()..failTask = 'second';
      final first = _task.copyWith(
        timeMode: TimeMode.exact,
        dueAt: DateTime(2025, 3, 4, 11),
      );
      await _pump(
        tester,
        server,
        OverdueActions(
          tasks: [
            first,
            first.copyWith(taskId: 'second'),
          ],
          busy: false,
        ),
      );
      await _tap(tester, _key('batch-overdue'));
      await _tap(tester, find.text('转为弹性任务'));
      expect(find.textContaining('未调整 1 项'), findsOneWidget);
      await _tap(tester, find.text('撤销'));
      final writes = server.requests.where((o) => o.method == 'PATCH').toList();
      expect(writes.length, 3);
      expect(writes.last.path, endsWith('/task'));
      expect(writes.last.headers['If-Match'], '"v4"');
      expect(
        writes.last.data['due_at'],
        first.dueAt!.toUtc().toIso8601String(),
      );
    },
  );
  testWidgets(
    'Keyboard navigation follows visible cards and opens the focused task',
    (tester) async {
      String? open;
      await _pump(
        tester,
        _Server(),
        Column(
          children: [
            for (final id in ['first', 'second'])
              ScheduleFocus(
                task: _task.copyWith(taskId: id),
                onOpen: () => open = id,
                child: Text(id),
              ),
          ],
        ),
      );
      expect(ScheduleFocus.navigate(), isTrue);
      await tester.pumpAndSettle();
      expect(ScheduleFocus.selected?.taskId, 'first');
      ScheduleFocus.navigate();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(open, 'second');
      ScheduleFocus.navigate(reverse: true);
      await tester.pumpAndSettle();
      expect(ScheduleFocus.selected?.taskId, 'first');
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );
  testWidgets(
    'Assignment advice is scoped, AI is opt-in and creation needs confirmation',
    (tester) async {
      final server = _Server();
      await _pump(tester, server, _open(true));
      await _tap(tester, find.text('open'));
      expect(server.requests.single.queryParameters['assignee_id'], 'u1');
      expect(find.text('李明 · 3'), findsOneWidget);
      await _tap(tester, _key('generate-task-suggestions'));
      expect(server.requests.last.data, {'assignee_id': 'u1', 'hint': '确认交付'});
      await _tap(tester, find.text('检查交付版本'));
      expect(server.requests.last.queryParameters['assignee_id'], 'u2');
      expect(server.requests.where((r) => r.path.endsWith('/tasks')), isEmpty);
      await _tap(tester, find.text('创建任务'));
      expect(server.requests.last.data, containsPair('title', '检查交付版本'));
      expect(server.requests.last.data, containsPair('duration_minutes', 75));
      expect(server.requests.last.data, containsPair('assignee_id', 'u2'));
      expect(server.requests.last.data, containsPair('checklist', ['核对设计稿']));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('Compact create form shows deterministic slots without AI', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server, _open(true), ai: false, width: 360);
    await _tap(tester, find.text('open'));
    await _tap(tester, _key('toggle-suggestions'));
    expect(find.text('整理交付清单'), findsOneWidget);
    expect(_key('generate-task-suggestions'), findsNothing);
    expect(server.requests.single.method, 'GET');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Natural language negotiation produces an editable draft, not a submission',
    (tester) async {
      final server = _Server();
      await _pump(tester, server, _open(false), width: 390);
      await _tap(tester, find.text('open'));
      await _tap(tester, _key('generate-negotiations'));
      expect(find.text('AI · 只评审内容'), findsOneWidget);
      await tester.enterText(_key('negotiate-raw-input'), '请先评审内容');
      await _tap(tester, _key('parse-negotiation'));
      expect(server.requests.last.data, {'message': '请先评审内容'});
      expect(find.text('先评审，再交付'), findsOneWidget);
      expect(find.text('确认文案\n内容评审'), findsOneWidget);
      await _tap(tester, _key('negotiate-submit-btn'));
      expect(server.requests.last.data['parse_source'], 'llm');
      expect(
        server.requests.last.data['proposed_changes'],
        _proposal['proposed_changes'],
      );
    },
  );

  testWidgets(
    'Week drag snaps to quarters, previews, resizes and respects ownership',
    (tester) async {
      final server = _Server();
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day, 12);
      final task = _task.copyWith(timeMode: TimeMode.exact, dueAt: start);
      final moves = <(DateTime, int)>[];
      var previews = 0;
      Widget grid(String id) => WeekGridView(
        tasks: [task],
        scopesById: const {},
        currentUserId: id,
        onOpenTask: (_) {},
        onReschedule: (t, d, m) async {
          moves.add((d, m));
        },
        onPreview: (task, start, duration) async {
          previews++;
          return null;
        },
      );
      await _pump(tester, server, grid('u1'));
      final handle = find.byType(WeekDragHandle);
      await tester.ensureVisible(handle);
      await tester.pumpAndSettle();
      final rect = tester.getRect(handle);
      final gesture = await tester.startGesture(
        rect.center,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 42));
      await tester.pump();
      expect(_key('week-preview'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      expect(previews, 1);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves.single, (start.add(const Duration(minutes: 45)), 60));
      final resize = await tester.startGesture(
        rect.bottomCenter - const Offset(0, 4),
        kind: PointerDeviceKind.mouse,
      );
      await resize.moveBy(const Offset(0, 8));
      await resize.moveBy(const Offset(0, 20));
      await resize.up();
      await tester.pumpAndSettle();
      expect(moves.last, (start, 90));
      await _pump(tester, server, grid('u2'));
      expect(handle, findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'Phone day picker and long press do not turn ordinary scrolling into edits',
    (tester) async {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day, 12);
      final monday = start.subtract(Duration(days: start.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      final moves = <DateTime>[];
      await _pump(
        tester,
        _Server(),
        WeekGridView(
          tasks: [_task.copyWith(timeMode: TimeMode.exact, dueAt: sunday)],
          scopesById: const {},
          currentUserId: 'u1',
          onOpenTask: (_) {},
          onReschedule: (t, d, m) async {
            moves.add(d);
          },
        ),
        width: 360,
      );
      await _tap(tester, find.text('1日'));
      await _tap(tester, _key('week-day-0'));
      final handle = find.byType(WeekDragHandle);
      expect(handle, findsNothing);
      await _tap(tester, _key('week-day-6'));
      await tester.ensureVisible(handle);
      await tester.drag(handle, const Offset(0, -28));
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
      await tester.ensureVisible(handle);
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(const Offset(0, 28));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(moves.single, sunday.add(const Duration(minutes: 30)));
    },
  );

  testWidgets(
    'Hard conflicts stop writes, successful moves undo with the returned version',
    (tester) async {
      final server = _Server()..blocked = true;
      final start = DateTime(2026, 12, 28, 11);
      await _pump(
        tester,
        server,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => rescheduleTask(context, _task, start, 60),
            child: const Text('move'),
          ),
        ),
      );
      await _tap(tester, find.text('move'));
      expect(server.requests.single.path, endsWith('/ripple-preview'));
      server.blocked = false;
      await _tap(tester, find.text('move'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('撤销'));
      final writes = server.requests.where((o) => o.method == 'PATCH').toList();
      expect(writes.length, 2);
      expect(writes.first.headers['If-Match'], '"v3"');
      expect(writes.last.headers['If-Match'], '"v4"');
      expect(writes.last.data, containsPair('clear_due_at', true));
      expect(writes.last.data, containsPair('time_mode', 'TBD'));
    },
  );

  testWidgets(
    'Tablet Android showQuickCreate opens centered Dialog with suggestions expanded',
    (tester) async {
      final server = _Server();
      await _pump(tester, server, _open(true), width: 820);
      await _tap(tester, find.text('open'));
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('整理交付清单'), findsOneWidget);
      expect(find.text('李明 · 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'Phone Android showQuickCreate opens BottomSheet',
    (tester) async {
      final server = _Server();
      await _pump(tester, server, _open(true), width: 390);
      await _tap(tester, find.text('open'));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}
