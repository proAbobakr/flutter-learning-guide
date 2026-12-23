import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'network/api_client.dart';
import 'network/fake_server.dart';

/// Pass `--dart-define=API_BASE_URL=https://...` to use a real backend.
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
const usesFakeServer = apiBaseUrl == '';

// These providers play the role of Hilt modules.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

final fakeServerProvider = Provider<FakeServer>(
  (ref) => FakeServer(ref.watch(sharedPreferencesProvider)),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: usesFakeServer ? 'https://fake.local' : apiBaseUrl,
    adapter: usesFakeServer ? ref.watch(fakeServerProvider) : null,
  ),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  void select(ThemeMode mode) {
    state = mode;
    ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class LifecycleLog extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String event) => state = [event, ...state.take(19)];
}

final lifecycleLogProvider = NotifierProvider<LifecycleLog, List<String>>(
  LifecycleLog.new,
);
