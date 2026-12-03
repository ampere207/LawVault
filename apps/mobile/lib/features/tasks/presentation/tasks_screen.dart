import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScreenHeader(eyebrow: 'Field', title: 'Tasks'),
      Expanded(
        child: EmptyState(
          icon: LucideIcons.clipboardList,
          title: 'No tasks assigned',
          body:
              'Tasks your investigator assigns appear here, and stay available offline. Task assignment arrives in milestone P3.2.',
        ),
      ),
    ],
  );
}
