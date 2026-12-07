import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';

/// Tasks assigned to the signed-in officer, and whether they came from the offline copy.
typedef MyTasks = ({List<Task> tasks, bool offline, DateTime? fetchedAt});

/// From the server when reachable (then kept in the encrypted local database), otherwise the last copy, so an
/// officer sees their tasks with no signal (spec §18).
final FutureProvider<MyTasks> myTasksProvider =
    FutureProvider.autoDispose<MyTasks>((ref) async {
      final db = await ref.watch(queueDbProvider.future);
      try {
        final r = await ref.watch(apiProvider).getTasksApi().listMyTasks();
        final tasks = r.data!.items;
        final now = DateTime.now();
        await db.replaceCachedTasks([
          for (final t in tasks)
            CachedTask(id: t.id, json: jsonEncode(t.toJson()), fetchedAt: now),
        ]);
        return (tasks: tasks, offline: false, fetchedAt: now);
      } on Object catch (e) {
        final f = CaptureFailure.from(e);
        if (f.code != 'OFFLINE') throw f;
        final rows = await db.cachedTaskList();
        return (
          tasks: sortTasks([for (final r in rows) ?_decode(r.json)]),
          offline: true,
          fetchedAt: rows.isEmpty ? null : rows.first.fetchedAt,
        );
      }
    });

/// A cached copy written by an older app version may no longer match the API model: it is skipped (the next online
/// fetch replaces the cache) rather than shown with guessed fields.
Task? _decode(String json) {
  try {
    return Task.fromJson(jsonDecode(json) as Map<String, dynamic>);
  } on Object {
    return null;
  }
}

/// Open first, then by due time (undated last), then newest.
List<Task> sortTasks(List<Task> tasks) => [...tasks]
  ..sort((a, b) {
    final open = (a.status == TaskStatus.OPEN ? 0 : 1).compareTo(
      b.status == TaskStatus.OPEN ? 0 : 1,
    );
    if (open != 0) return open;
    final ad = a.dueAt;
    final bd = b.dueAt;
    if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
    if (ad != null && bd == null) return -1;
    if (ad == null && bd != null) return 1;
    return b.createdAt.compareTo(a.createdAt);
  });

/// Due state for display; recomputed on the phone so an offline copy still turns overdue.
bool isOverdue(Task t, DateTime now) =>
    t.status == TaskStatus.OPEN && t.dueAt != null && t.dueAt!.isBefore(now);
