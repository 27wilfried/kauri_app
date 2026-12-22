import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_shell.dart';
import 'state/kauri_store.dart';
import 'theme/kauri_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = KauriStore(storage: SharedPrefsKauriStorage(prefs));
  await store.load();
  runApp(KauriApp(store: store));
}

class KauriApp extends StatelessWidget {
  const KauriApp({super.key, required this.store});

  final KauriStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Kauri',
          debugShowCheckedModeBanner: false,
          theme: buildKauriTheme(Brightness.light),
          darkTheme: buildKauriTheme(Brightness.dark),
          themeMode: store.themeMode,
          home: AppShell(store: store),
        );
      },
    );
  }
}
