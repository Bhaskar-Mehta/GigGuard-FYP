import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'core/api_client.dart';
import 'core/theme.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadFonts();
  final api = ApiClient();
  await api.loadToken(); // is somebody already logged in?
  await api.settings.load();
  runApp(GigGuardApp(api: api));
}

class GigGuardApp extends StatefulWidget {
  final ApiClient api;
  const GigGuardApp({super.key, required this.api});

  @override
  State<GigGuardApp> createState() => _GigGuardAppState();
}

class _GigGuardAppState extends State<GigGuardApp> {
  // Lets us change screen from outside a screen (needed for logout and 401).
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.api.onLoggedOut = _goToLogin;
  }

  /// Close every open screen and show Login.
  void _goToLogin(String? message) {
    _navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(api: widget.api, message: message),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GigGuard',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      navigatorKey: _navigatorKey,
      // On a wide browser window, keep the app in a phone-like column.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final width = min(media.size.width, 430.0);
        return ColoredBox(
          color: AppColors.cream,
          child: Center(
            child: SizedBox(
              width: width,
              // Tell pages and dialogs the real width of the column.
              child: MediaQuery(
                data: media.copyWith(size: Size(width, media.size.height)),
                child: child!,
              ),
            ),
          ),
        );
      },
      home: widget.api.isLoggedIn
          ? MainShell(api: widget.api)
          : LoginScreen(api: widget.api),
    );
  }
}
