import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';

// The stream event and action are discriminated unions in the contract. The generated Dart models flatten a
// union into one class with every branch's fields required, so these two are decoded here by `type`/`kind`.
// Segments, citations and the message envelope use the generated models.

/// One event of the copilot answer stream (SSE).
sealed class CopilotEvent {
  const CopilotEvent();
}

/// A pipeline stage (RETRIEVING, GENERATING, VERIFYING); no answer text is streamed before verification.
final class CopilotStage extends CopilotEvent {
  const CopilotStage(this.stage);
  final String stage;
}

final class CopilotReply extends CopilotEvent {
  const CopilotReply(this.answer);
  final CopilotReplyAnswer answer;
}

final class CopilotError extends CopilotEvent {
  const CopilotError(this.code, this.title);
  final String code;
  final String title;
}

/// A suggested action. It is only ever shown as a button; nothing runs until the officer confirms.
sealed class ProposedAction {
  const ProposedAction(this.label);
  final String label;
}

final class OpenEvidenceAction extends ProposedAction {
  const OpenEvidenceAction(
    super.label, {
    required this.evidenceId,
    required this.ref,
  });
  final String evidenceId;
  final String ref;
}

final class ReviewCorrelationAction extends ProposedAction {
  const ReviewCorrelationAction(
    super.label, {
    required this.correlationId,
    required this.ref,
  });
  final String correlationId;
  final String ref;
}

final class CreateTaskAction extends ProposedAction {
  const CreateTaskAction(
    super.label, {
    required this.title,
    this.instructions,
    this.lat,
    this.lon,
    this.basedOn,
  });
  final String title;
  final String? instructions;
  final double? lat;
  final double? lon;
  final String? basedOn;
}

/// The verified answer (post-verify already ran in the AI service and the API's isolation guard).
class CopilotReplyAnswer {
  const CopilotReplyAnswer({
    required this.intent,
    required this.segments,
    required this.citations,
    required this.actions,
    required this.notFound,
    required this.legal,
    required this.engine,
    required this.model,
    required this.external,
    required this.dropped,
  });

  factory CopilotReplyAnswer.fromJson(Map<String, dynamic> j) =>
      CopilotReplyAnswer(
        intent: j['intent'] as String,
        segments: [
          for (final s in j['segments'] as List)
            CopilotSegment.fromJson(s as Map<String, dynamic>),
        ],
        citations: [
          for (final c in j['citations'] as List)
            CopilotCitation.fromJson(c as Map<String, dynamic>),
        ],
        actions: [
          for (final a in j['actions'] as List)
            if (decodeAction(a as Map<String, dynamic>)
                case final ProposedAction p)
              p,
        ],
        notFound: j['notFound'] as bool,
        legal: j['legal'] as bool,
        engine: j['engine'] as String,
        model: j['model'] as String,
        external: j['external'] as bool,
        dropped: (j['dropped'] as num).toInt(),
      );

  final String intent;
  final List<CopilotSegment> segments;
  final List<CopilotCitation> citations;
  final List<ProposedAction> actions;
  final bool notFound;
  final bool legal;

  /// OLLAMA (local), ANTHROPIC (external, redacted) or EXTRACTIVE (no model).
  final String engine;
  final String model;
  final bool external;

  /// Sentences post-verify removed as unsupported.
  final int dropped;
}

double? _num(Object? v) => v is num ? v.toDouble() : null;

/// Unknown kinds are ignored (whitelist).
ProposedAction? decodeAction(Map<String, dynamic> a) {
  final label = a['label'] as String? ?? '';
  return switch (a['kind']) {
    'OPEN_EVIDENCE' => OpenEvidenceAction(
      label,
      evidenceId: a['evidenceId'] as String,
      ref: a['ref'] as String,
    ),
    'REVIEW_CORRELATION' => ReviewCorrelationAction(
      label,
      correlationId: a['correlationId'] as String,
      ref: a['ref'] as String,
    ),
    'CREATE_TASK' => CreateTaskAction(
      label,
      title: a['title'] as String,
      instructions: a['instructions'] as String?,
      lat: _num(a['lat']),
      lon: _num(a['lon']),
      basedOn: a['basedOn'] as String?,
    ),
    _ => null,
  };
}

CopilotEvent decodeEvent(Map<String, dynamic> e) => switch (e['type']) {
  'status' => CopilotStage(e['stage'] as String),
  'answer' => CopilotReply(
    CopilotReplyAnswer.fromJson(
      (e['message'] as Map<String, dynamic>)['answer'] as Map<String, dynamic>,
    ),
  ),
  'error' => CopilotError(
    e['code'] as String? ?? 'ERROR',
    e['title'] as String? ?? 'The copilot failed.',
  ),
  _ => const CopilotError('BAD_EVENT', 'The server sent an unexpected reply.'),
};

/// Splits a `text/event-stream` body into the JSON of each `data:` frame.
Stream<Map<String, dynamic>> sseFrames(Stream<List<int>> bytes) async* {
  final buf = StringBuffer();
  await for (final chunk in bytes.cast<List<int>>().transform(utf8.decoder)) {
    buf.write(chunk);
    // Normalise CRLF on the whole buffer so a pair split across chunks is still caught.
    var rest = buf.toString().replaceAll('\r\n', '\n');
    buf.clear();
    int end;
    while ((end = rest.indexOf('\n\n')) >= 0) {
      final frame = rest.substring(0, end);
      rest = rest.substring(end + 2);
      final data = frame
          .split('\n')
          .where((l) => l.startsWith('data:'))
          .map((l) => l.substring(5).trimLeft())
          .join('\n');
      if (data.isNotEmpty) yield jsonDecode(data) as Map<String, dynamic>;
    }
    buf.write(rest);
  }
}

abstract interface class CopilotRepository {
  Future<String> openSession(String caseId);
  Stream<CopilotEvent> ask(String sessionId, String question);
  Future<void> createTask(String caseId, CreateTaskAction task);
}

final _rng = Random.secure();
String _idempotencyKey() => List.generate(
  16,
  (_) => _rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();

class ApiCopilotRepository implements CopilotRepository {
  ApiCopilotRepository(this._api);
  final LawvaultApi _api;

  @override
  Future<String> openSession(String caseId) async {
    try {
      final r = await _api.getCopilotApi().createCopilotSession(
        idempotencyKey: _idempotencyKey(),
        createCopilotSession: CreateCopilotSession(caseId: caseId),
      );
      return r.data!.id;
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  @override
  Stream<CopilotEvent> ask(String sessionId, String question) async* {
    final Response<ResponseBody> r;
    try {
      r = await _api.dio.post<ResponseBody>(
        '/copilot/sessions/$sessionId/messages',
        data: {'question': question},
        options: Options(
          responseType: ResponseType.stream,
          headers: {'accept': 'text/event-stream'},
          // A local model can take minutes on a laptop GPU; the API bounds it (COPILOT_TIMEOUT_MS).
          receiveTimeout: const Duration(minutes: 4),
        ),
      );
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
    yield* sseFrames(r.data!.stream).map(decodeEvent);
  }

  @override
  Future<void> createTask(String caseId, CreateTaskAction task) async {
    try {
      await _api.getTasksApi().createTask(
        id: caseId,
        idempotencyKey: _idempotencyKey(),
        createTaskRequest: CreateTaskRequest(
          title: task.title,
          instructions: task.instructions,
          lat: task.lat!,
          lon: task.lon!,
        ),
      );
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }
}

final copilotRepositoryProvider = Provider<CopilotRepository>(
  (ref) => ApiCopilotRepository(ref.watch(apiProvider)),
);
