import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/capture/application/upload_queue.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

final FutureProvider<List<CaseSummary>> openCasesProvider =
    FutureProvider.autoDispose<List<CaseSummary>>(
      (ref) => ref.watch(captureRepositoryProvider).openCases(),
    );

/// Basic capture (P1.6): pick a case, take a photo or video with the system camera, then it is fingerprinted on
/// this phone and uploaded. Hardware-key signing and attestation arrive in P2.1.
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  final _title = TextEditingController();
  String? _caseId;
  String? _cameraError;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _capture(List<CaseSummary> cases, {required bool video}) async {
    final c = cases.firstWhere((x) => x.id == _caseId);
    setState(() {
      _busy = true;
      _cameraError = null;
    });
    try {
      final picker = ImagePicker();
      final file = video
          ? await picker.pickVideo(
              source: ImageSource.camera,
              maxDuration: const Duration(minutes: 10),
            )
          : await picker.pickImage(source: ImageSource.camera);
      if (file == null || !mounted) return;
      final title = _title.text.trim().isEmpty
          ? '${video ? 'Video' : 'Photo'} '
                '${DateTime.now().toLocal().toString().substring(0, 16)}'
          : _title.text.trim();
      await ref
          .read(uploadQueueProvider.notifier)
          .add(path: file.path, forCase: c, title: title);
      _title.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Added to the queue. It is being fingerprinted on this phone.',
          ),
        ),
      );
      context.go(Routes.queue);
    } on PlatformException catch (e) {
      setState(
        () => _cameraError = e.code.contains('access_denied')
            ? 'Camera access is off for LawVault. Allow it in your phone’s '
                  'settings, then try again.'
            : 'The camera could not be opened (${e.code}).',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _failed(Object e) {
    final f = CaptureFailure.from(e);
    final offline = f.code == 'OFFLINE';
    final denied = f.code == 'FORBIDDEN' || f.code == 'HTTP_403';
    return EmptyState(
      icon: offline
          ? LucideIcons.wifiOff
          : (denied ? LucideIcons.lock : LucideIcons.triangleAlert),
      title: offline
          ? 'You’re offline'
          : denied
          ? 'No permission to capture'
          : 'Cases could not be loaded',
      body: offline
          ? 'Capture needs a connection in this version: reconnect to pick a '
                'case. Offline capture arrives in P2.2.'
          : f.message,
      action: denied
          ? null
          : OutlinedButton(
              onPressed: () => ref.invalidate(openCasesProvider),
              child: const Text('Retry'),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final cases = ref.watch(openCasesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Secure capture', title: 'Capture'),
        Expanded(
          child: cases.when(
            loading: () => const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Loading cases'),
            ),
            error: (e, _) => _failed(e),
            data: (list) {
              if (list.isEmpty) {
                return EmptyState(
                  icon: LucideIcons.folderOpen,
                  title: 'No open cases',
                  body:
                      'You can capture evidence once you are a member of an '
                      'open case. Ask your investigator to add you.',
                  action: OutlinedButton(
                    onPressed: () => ref.invalidate(openCasesProvider),
                    child: const Text('Refresh'),
                  ),
                );
              }
              final selected = list.any((c) => c.id == _caseId)
                  ? _caseId
                  : null;
              final ready = selected != null && !_busy;
              return ListView(
                padding: const EdgeInsets.all(LvSpace.s6),
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Case'),
                    items: [
                      for (final c in list)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            '${c.code} · ${c.title}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _caseId = v),
                  ),
                  const SizedBox(height: LvSpace.s4),
                  TextField(
                    controller: _title,
                    maxLength: 200,
                    decoration: const InputDecoration(
                      labelText: 'Title (optional)',
                    ),
                  ),
                  const SizedBox(height: LvSpace.s4),
                  Row(
                    spacing: LvSpace.s3,
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: ready
                              ? () => _capture(list, video: false)
                              : null,
                          icon: const Icon(LucideIcons.camera),
                          label: const Text('Photo'),
                        ),
                      ),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: ready
                              ? () => _capture(list, video: true)
                              : null,
                          icon: const Icon(LucideIcons.video),
                          label: const Text('Video'),
                        ),
                      ),
                    ],
                  ),
                  if (_cameraError != null) ...[
                    const SizedBox(height: LvSpace.s3),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _cameraError!,
                        style: LvType.bodyS.copyWith(color: lv.stateMismatch),
                      ),
                    ),
                  ],
                  const SizedBox(height: LvSpace.s6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LvSpace.s3,
                    children: [
                      Icon(LucideIcons.fingerprint, color: lv.brandBrass),
                      Expanded(
                        child: Text(
                          'The SHA-256 fingerprint is taken on this phone '
                          'before upload; the server checks the file against '
                          'it and registers it on the ledger. Keep the app '
                          'open until the Queue shows it registered. '
                          'Hardware-key signing arrives in P2.1.',
                          style: LvType.bodyS.copyWith(color: lv.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
