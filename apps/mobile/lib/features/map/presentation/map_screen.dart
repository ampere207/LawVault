import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScreenHeader(eyebrow: 'Field', title: 'Map'),
      Expanded(
        child: EmptyState(
          icon: LucideIcons.map,
          title: 'Map arrives in P3.2',
          body:
              'Your tasks and your own captures with GPS accuracy halos. Missing GPS is shown as missing, never guessed.',
        ),
      ),
    ],
  );
}
