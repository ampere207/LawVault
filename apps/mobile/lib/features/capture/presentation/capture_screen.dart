import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.captureSealed)));
      context.go(Routes.queue);
    } on PlatformException catch (e) {
      setState(
        () => _cameraError = e.code.contains('access_denied')
            ? context.l10n.captureCameraDenied
            : context.l10n.captureCameraError(e.code),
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
      title: denied
          ? context.l10n.captureNoPermissionTitle
          : context.l10n.captureLoadFailedTitle,
      body: failureText(context.l10n, f.code, f.message),
      action: denied
          ? null
          : OutlinedButton(
              onPressed: () => ref.invalidate(captureCasesProvider),
              child: Text(context.l10n.retry),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    final cases = ref.watch(captureCasesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(eyebrow: t.captureEyebrow, title: t.captureTitle),
        Expanded(
          child: cases.when(
            loading: () => Center(
              child: CircularProgressIndicator(
                semanticsLabel: t.captureLoadingCases,
              ),
            ),
            error: (e, _) => _failed(e),
            data: (result) {
              final list = result.cases;
              if (list.isEmpty) {
                return EmptyState(
                  icon: LucideIcons.folderOpen,
                  title: t.captureNoCasesTitle,
                  body: result.offline
                      ? t.captureNoCasesOffline
                      : t.captureNoCasesOnline,
                  action: OutlinedButton(
                    onPressed: () => ref.invalidate(captureCasesProvider),
                    child: Text(t.refresh),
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
                            t.captureOfflineBanner,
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
                    decoration: InputDecoration(labelText: t.captureCaseLabel),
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
                    decoration: InputDecoration(labelText: t.captureTitleLabel),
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
                          label: Text(t.capturePhoto),
                        ),
                      ),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: ready
                              ? () => _capture(list, video: true)
                              : null,
                          icon: const Icon(LucideIcons.video),
                          label: Text(t.captureVideo),
                        ),
                      ),
                    ],
                  ),
                  if (_sealing != null) ...[
                    const SizedBox(height: LvSpace.s3),
                    LinearProgressIndicator(
                      value: _sealing,
                      semanticsLabel: t.captureSealing,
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
                          t.captureExplainer,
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
