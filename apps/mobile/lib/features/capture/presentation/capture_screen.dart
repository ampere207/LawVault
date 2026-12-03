import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Capture (P2.2): pick a case (cached for offline use), take a photo or video; the file is fingerprinted and
/// encrypted into the queue on this phone, signed when the phone is enrolled, and synced when a network is there.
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
  double? _sealing;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _capture(List<CachedCase> cases, {required bool video}) async {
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
          .read(syncControllerProvider.notifier)
          .add(
            path: file.path,
            forCase: c,
            title: title,
            captureMode: video ? 'VIDEO' : 'PHOTO',
            onSealing: (f) => mounted ? setState(() => _sealing = f) : null,
          );
      _title.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sealed into the encrypted queue on this phone. It uploads when a network is available.',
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
      if (mounted) {
        setState(() {
          _busy = false;
          _sealing = null;
        });
      }
    }
  }

  /// Offline is handled by the cached case list; what is left here is a refusal or a server error.
  Widget _failed(Object e) {
    final f = CaptureFailure.from(e);
    final denied = f.code == 'FORBIDDEN' || f.code == 'HTTP_403';
    return EmptyState(
      icon: denied ? LucideIcons.lock : LucideIcons.triangleAlert,
      title: denied ? 'No permission to capture' : 'Cases could not be loaded',
      body: f.message,
      action: denied
          ? null
          : OutlinedButton(
              onPressed: () => ref.invalidate(captureCasesProvider),
              child: const Text('Retry'),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final cases = ref.watch(captureCasesProvider);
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
            data: (result) {
              final list = result.cases;
              if (list.isEmpty) {
                return EmptyState(
                  icon: LucideIcons.folderOpen,
                  title: 'No open cases',
                  body: result.offline
                      ? 'You’re offline and no cases are saved on this phone yet. Connect once to load your '
                            'open cases; after that you can capture offline.'
                      : 'You can capture evidence once you are a member of an '
                            'open case. Ask your investigator to add you.',
                  action: OutlinedButton(
                    onPressed: () => ref.invalidate(captureCasesProvider),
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
                  if (result.offline) ...[
                    Row(
                      spacing: LvSpace.s2,
                      children: [
                        Icon(
                          LucideIcons.wifiOff,
                          size: 18,
                          color: lv.statePending,
                        ),
                        Expanded(
                          child: Text(
                            'Offline: cases saved on this phone. Captures wait in the queue.',
                            style: LvType.bodyS.copyWith(
                              color: lv.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LvSpace.s4),
                  ],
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
                  if (_sealing != null) ...[
                    const SizedBox(height: LvSpace.s3),
                    LinearProgressIndicator(
                      value: _sealing,
                      semanticsLabel: 'Sealing on this phone',
                    ),
                  ],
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
                          'The SHA-256 fingerprint is taken and the file is '
                          'encrypted on this phone at capture. When the phone '
                          'is enrolled, the record is signed with its hardware '
                          'key. The server checks both and registers the item '
                          'on the ledger when it syncs.',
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
