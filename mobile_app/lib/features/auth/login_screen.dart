import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatting.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'finish_login.dart';
import 'forgotten_password_screen.dart';
import 'google_login.dart';
import 'password_field.dart';
import 'register_screen.dart';

/// Design screen 1.
class LoginScreen extends StatefulWidget {
  final ApiClient api;
  final String? message; // for example "Your session has expired"
  final GoogleLogin google; // the tests pass a fake one
  const LoginScreen({
    super.key,
    required this.api,
    this.message,
    this.google = const GoogleLogin(),
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _keepSignedIn = true;
  bool _busy = false;
  late String? _error = widget.message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Runs one kind of login. [getAnswer] returns the backend's answer with the
  /// token, or null when the user stopped. Errors are shown in the red box.
  Future<void> _run(Future<dynamic> Function() getAnswer) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final answer = await getAnswer();
      if (answer == null || !mounted) return;
      await finishLogin(context, widget.api, answer, remember: _keepSignedIn);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GoogleLoginException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    _run(
      () => widget.api.post('/auth/login', {
        'email': _email.text.trim(),
        'password': _password.text,
      }),
    );
  }

  void _loginWithGoogle() {
    _run(() async {
      final idToken = await widget.google.getIdToken();
      if (idToken == null) return null; // closed the Google window
      return widget.api.post('/auth/google', {'id_token': idToken});
    });
  }

  Future<void> _openForgottenPassword() async {
    final email = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ForgottenPasswordScreen(
          api: widget.api,
          email: _email.text.trim(),
          remember: _keepSignedIn,
        ),
      ),
    );
    // Only a finished password reset returns an email.
    if (email == null || !mounted) return;
    _email.text = email;
    _password.clear();
    setState(() => _error = null);
    showMessage(context, 'Password changed. Please log in.');
  }

  /// The register screen returns the new email, so we can fill it in here.
  Future<void> _openRegister() async {
    final email = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => RegisterScreen(api: widget.api)),
    );
    if (email == null || !mounted) return;
    _email.text = email;
    setState(() => _error = null);
    showMessage(context, 'Account created. Please log in.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // The column is at least as high as the screen, and spaceBetween puts
        // the free space between its three parts: top, form and bottom. When
        // there is no free space (small phone, keyboard open) it scrolls.
        child: LayoutBuilder(
          builder: (context, screen) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: screen.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_top(), _form(), _bottom()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _top() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _logo(),
      const SizedBox(height: 16),
      Text('Plan around the\nmoney that’s coming.', style: lora(29)),
      // An error takes the place of the tagline, so the screen still fits.
      if (_error != null)
        ErrorBox(_error!)
      else ...[
        const SizedBox(height: 8),
        Text(
          'GigGuard learns from your income and spending and shows you '
          'the next 30 days.',
          style: inter(14, color: AppColors.muted, height: 1.4),
        ),
      ],
    ],
  );

  Widget _form() => Form(
    key: _formKey,
    child: Column(
      children: [
        LabeledField(
          'Email',
          marginTop: 16,
          child: TextFormField(
            key: const Key('email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            style: inter(14.5),
            validator: (text) =>
                looksLikeEmail(text ?? '') ? null : 'Enter a valid email',
          ),
        ),
        PasswordField(
          controller: _password,
          marginTop: 16,
          validator: (text) =>
              (text ?? '').isEmpty ? 'Enter your password' : null,
          onSubmitted: _login,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text('Keep me signed in', style: inter(14))),
            AppSwitch(
              value: _keepSignedIn,
              onChanged: (value) => setState(() => _keepSignedIn = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppButton(label: 'Log in', busy: _busy, onPressed: _login),
        const SizedBox(height: 10), // + 6 inside the link = 16
        TextLink(
          'Forgotten password?',
          size: 15,
          onTap: _openForgottenPassword,
        ),
        const SizedBox(height: 10),
        _orDivider(),
        const SizedBox(height: 16),
        AppButton(
          label: 'Continue with Google',
          outlined: true,
          icon: Text(
            'G',
            style: inter(
              15,
              weight: FontWeight.w700,
              color: const Color(0xFF4285F4),
            ),
          ),
          onPressed: _loginWithGoogle,
        ),
      ],
    ),
  );

  Widget _bottom() => Column(
    children: [
      const SizedBox(height: 10), // + 6 inside the link = 16
      _registerLink(),
      const SizedBox(height: 10),
      _footer(),
    ],
  );

  /// A thin line with "or" in the middle.
  Widget _orDivider() {
    const line = Expanded(child: Divider(height: 1, color: AppColors.line));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('or', style: inter(13, color: AppColors.muted)),
        ),
        line,
      ],
    );
  }

  Widget _logo() => Container(
    width: 48,
    height: 48,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: greenGradient,
      borderRadius: BorderRadius.circular(15),
    ),
    child: const AppIcon(
      AppIcons.trend,
      size: 24,
      color: Colors.white,
      strokeWidth: 2,
    ),
  );

  Widget _registerLink() => Center(
    child: InkWell(
      onTap: _busy ? null : _openRegister,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Text.rich(
          TextSpan(
            text: 'New to GigGuard? ',
            style: inter(14, color: AppColors.muted),
            children: [
              TextSpan(
                text: 'Create an account',
                style: inter(
                  14,
                  weight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Shield and text in one centred row. FittedBox makes the row a little
  /// smaller when the phone is narrow, so the text always stays on one line.
  Widget _footer() => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.shield, size: 14, color: AppColors.faint),
          const SizedBox(width: 6),
          Text(
            'Your password is stored securely and your data is never sold',
            textAlign: TextAlign.center,
            style: inter(11.5, color: AppColors.faint),
          ),
        ],
      ),
    ),
  );
}
