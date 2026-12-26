import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../shell/main_shell.dart';

/// The last step of every kind of login (password, code, Google): keep the
/// token from the backend and open Home, closing all login screens.
Future<void> finishLogin(
  BuildContext context,
  ApiClient api,
  dynamic answer, {
  required bool remember,
}) async {
  await api.saveToken(answer['access_token'], remember: remember);
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => MainShell(api: api)),
    (_) => false,
  );
}
