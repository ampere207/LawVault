import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScreenHeader(eyebrow: 'Sync', title: 'Queue'),
      Expanded(
        child: EmptyState(
          icon: LucideIcons.inbox,
          title: 'Nothing waiting to sync',
          body:
              'Captures made offline wait here, encrypted, and sync exactly once when you reconnect. Offline sync arrives in P2.2.',
        ),
      ),
    ],
  );
}
