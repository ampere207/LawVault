import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lawvault_mobile/features/tasks/data/my_tasks.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Configurable tile server (spec §18); OpenStreetMap by default, which asks for light use and attribution.
const _tileUrl = String.fromEnvironment(
  'MAP_TILE_URL',
  defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
);

/// A capture's place as the phone recorded it, read from its signed manifest.
typedef CapturePlace = ({
  String title,
  double lat,
  double lon,
  double? accuracyM,
});

/// Location from a capture's manifest JSON; null when the phone recorded none (never guessed).
CapturePlace? capturePlace(Capture c) {
  final raw = c.manifestJson;
  if (raw == null) return null;
  final m = jsonDecode(raw);
  if (m is! Map) return null;
  final loc = m['location'];
  if (loc is! Map || loc['lat'] is! num || loc['lon'] is! num) return null;
  return (
    title: c.title,
    lat: (loc['lat'] as num).toDouble(),
    lon: (loc['lon'] as num).toDouble(),
    accuracyM: (loc['accuracyM'] as num?)?.toDouble(),
  );
}

/// The officer's tasks (from the offline copy when there is no signal) and their own captures, with accuracy
/// halos. Captures without a location are counted, not placed.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final tasks = ref.watch(myTasksProvider).value?.tasks ?? const <Task>[];
    final captures = ref.watch(queueItemsProvider).value ?? const <Capture>[];
    final places = [for (final c in captures) ?capturePlace(c)];
    final unplaced = captures.length - places.length;
    final open = tasks.where((t) => t.status == TaskStatus.OPEN).toList();
    final points = [
      for (final t in open) LatLng(t.lat.toDouble(), t.lon.toDouble()),
      for (final p in places) LatLng(p.lat, p.lon),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Field', title: 'Map'),
        if (points.isEmpty)
          const Expanded(
            child: EmptyState(
              icon: LucideIcons.map,
              title: 'Nothing to show yet',
              body:
                  'Open tasks assigned to you and your own captures with a '
                  'location appear here. Missing GPS is shown as missing, '
                  'never guessed.',
            ),
          )
        else
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: points.length == 1
                    ? null
                    : CameraFit.coordinates(
                        coordinates: points,
                        padding: const EdgeInsets.all(LvSpace.s12),
                        maxZoom: 16,
                      ),
                initialCenter: points.first,
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: _tileUrl,
                  userAgentPackageName: 'org.lawvault.lawvault_mobile',
                ),
                CircleLayer(
                  circles: [
                    for (final t in open)
                      CircleMarker(
                        point: LatLng(t.lat.toDouble(), t.lon.toDouble()),
                        radius: t.radiusM.toDouble(),
                        useRadiusInMeter: true,
                        color: lv.brandBrass.withValues(alpha: 0.12),
                        borderColor: isOverdue(t, DateTime.now())
                            ? lv.stateMismatch
                            : lv.brandBrass,
                        borderStrokeWidth: 2,
                      ),
                    for (final p in places)
                      if (p.accuracyM != null)
                        CircleMarker(
                          point: LatLng(p.lat, p.lon),
                          radius: p.accuracyM!,
                          useRadiusInMeter: true,
                          color: lv.truthObserved.withValues(alpha: 0.1),
                          borderColor: lv.truthObserved.withValues(alpha: 0.4),
                          borderStrokeWidth: 1,
                        ),
                    for (final p in places)
                      CircleMarker(
                        point: LatLng(p.lat, p.lon),
                        radius: 6,
                        color: lv.truthObserved,
                        borderColor: lv.bgBase,
                        borderStrokeWidth: 1.5,
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    color: lv.bgBase.withValues(alpha: 0.7),
                    padding: const EdgeInsets.all(LvSpace.s1),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: LvType.caption.copyWith(color: lv.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(LvSpace.s4),
          child: Text(
            '${open.length} open task${open.length == 1 ? '' : 's'} · '
            '${places.length} capture${places.length == 1 ? '' : 's'} placed'
            '${unplaced > 0 ? ' · $unplaced without location (not placed)' : ''}',
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
        ),
      ],
    );
  }
}
