import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';

typedef TaskRevision = ({String taskId, int version});

final taskAttachmentsProvider = FutureProvider.autoDispose
    .family<List<TaskAttachmentItem>, TaskRevision>((ref, revision) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      return api.listTaskAttachments(revision.taskId);
    });

final taskHistoryProvider = FutureProvider.autoDispose
    .family<List<TaskAuditItem>, TaskRevision>((ref, revision) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      return api.taskHistory(revision.taskId);
    });
