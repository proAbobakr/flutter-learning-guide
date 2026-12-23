import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final events = ref.watch(lifecycleLogProvider);
    final server = ref.watch(fakeServerProvider);
    final title = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Theme', style: title),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {mode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).select(s.single),
          ),
          if (usesFakeServer)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Simulate offline'),
              subtitle: const Text('Requests fail until you turn this off'),
              value: server.offline,
              onChanged: (v) => setState(() => server.offline = v),
            ),
          const Divider(height: 32),
          Text('App lifecycle events', style: title),
          const SizedBox(height: 8),
          if (events.isEmpty)
            const Text('Switch to another app or tab, then come back.')
          else
            for (final event in events) Text(event),
        ],
      ),
    );
  }
}
