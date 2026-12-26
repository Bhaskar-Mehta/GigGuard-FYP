import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'code_input.dart';
import 'finish_login.dart';
import 'password_field.dart';

/// The steps, in order. "Back" always goes to the step before.
enum _Step { email, code, choice, newPassword }

/// "Forgotten password?": email -> code -> set a new password, or just log in.
/// After a new password it closes and returns the email to the login screen.
class ForgottenPasswordScreen extends StatefulWidget {
  final ApiClient api;
  final String email; // already typed on the login screen
  final bool remember; // "Keep me signed in"
  const ForgottenPasswordScreen({
    super.key,
    required this.api,
    required this.email,
    required this.remember,
  });

  @override
  State<ForgottenPasswordScreen> createState() =>
      _ForgottenPasswordScreenState();
}

class _ForgottenPasswordScreenState extends State<ForgottenPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  _Step _step = _Step.email;
  bool _busy = false;
  String? _error;

  // "Send a new code" is possible when this reaches 0.
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _goTo(_Step step) => setState(() {
    _step = step;
    _error = null;
  });

  void _back() {
    if (_busy) return;
    if (_step == _Step.email) {
      Navigator.pop(context);
    } else {
      _goTo(_Step.values[_step.index - 1]);
    }
  }

  // ---------- Talking to the backend ----------

  /// Shows the spinner while [action] runs, and its error if it fails.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      if (!mounted) return;
      // 400 = wrong or expired code. The backend only checks the code together
      // with the last step, so go back to the code step with empty boxes.
      if (e.statusCode == 400) {
        _code.clear();
        _step = _Step.code;
      }
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Also used by "Send a new code".
  void _sendCode() {
    if (_step == _Step.email && !_formKey.currentState!.validate()) return;
    _run(() async {
      await widget.api.post('/auth/forgot-password', {
        'email': _email.text.trim(),
      });
      if (!mounted) return;
      _code.clear();
      _startCountdown();
      _goTo(_Step.code);
    });
  }

  void _savePassword() {
    if (!_formKey.currentState!.validate()) return;
    _run(() async {
      await widget.api.post('/auth/reset-password', {
        'email': _email.text.trim(),
        'code': _code.text,
        'new_password': _password.text,
      });
      if (mounted) Navigator.pop(context, _email.text.trim());
    });
  }

  void _justLogIn() {
    _run(() async {
      final answer = await widget.api.post('/auth/otp/verify', {
        'email': _email.text.trim(),
        'code': _code.text,
      });
      if (!mounted) return;
      await finishLogin(context, widget.api, answer, remember: widget.remember);
    });
  }

  void _codeEntered() {
    if (_code.text.length == 6) {
      FocusScope.of(context).unfocus(); // close the keyboard
      _goTo(_Step.choice);
    } else {
      setState(() => _error = 'Enter the 6-digit code');
    }
  }

  void _startCountdown() {
    _secondsLeft = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  // ---------- The screen ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _Step.email,
      // The phone's back button goes one step back.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey(_step), // start each step at the top
            padding: pagePadding,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BackHeader(onBack: _back),
                  const SizedBox(height: 24),
                  ...switch (_step) {
                    _Step.email => _emailStep(),
                    _Step.code => _codeStep(),
                    _Step.choice => _choiceStep(),
                    _Step.newPassword => _newPasswordStep(),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Heading, explanation and the error box: the same in every step.
  List<Widget> _intro(String title, String text) => [
    Text(title, style: lora(28)),
    const SizedBox(height: 8),
    Text(text, style: inter(14, color: AppColors.muted, height: 1.45)),
    if (_error != null) ErrorBox(_error!),
  ];

  List<Widget> _emailStep() => [
    ..._intro(
      'Find your account',
      'Enter your email and we will send you a 6-digit code.',
    ),
    LabeledField(
      'Email',
      child: TextFormField(
        key: const Key('email'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        onFieldSubmitted: (_) => _sendCode(),
        style: inter(14.5),
        validator: (text) =>
            looksLikeEmail(text ?? '') ? null : 'Enter a valid email',
      ),
    ),
    const SizedBox(height: 24),
    AppButton(label: 'Send code', busy: _busy, onPressed: _sendCode),
  ];

  List<Widget> _codeStep() => [
    ..._intro(
      'Enter your code',
      'We sent a 6-digit code to your email, ${_email.text.trim()}. '
          'It works for 15 minutes.',
    ),
    LabeledField(
      '6-digit code',
      child: CodeInput(controller: _code, onCompleted: _codeEntered),
    ),
    const SizedBox(height: 24),
    AppButton(label: 'Continue', busy: _busy, onPressed: _codeEntered),
    const SizedBox(height: 16),
    Center(
      child: _secondsLeft == 0
          ? TextLink('Send a new code', onTap: _sendCode)
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Send a new code in $_secondsLeft s',
                style: inter(13, color: AppColors.muted),
              ),
            ),
    ),
  ];

  List<Widget> _choiceStep() => [
    ..._intro(
      'Choose what to do',
      'Set a new password if you no longer know the old one. You can also log '
          'in now and keep your password as it is.',
    ),
    const SizedBox(height: 24),
    AppButton(
      label: 'Set a new password',
      busy: _busy,
      onPressed: () => _goTo(_Step.newPassword),
    ),
    const SizedBox(height: 16),
    Center(child: TextLink('Just log me in', size: 15, onTap: _justLogIn)),
  ];

  List<Widget> _newPasswordStep() => [
    ..._intro(
      'Set a new password',
      'You will use it the next time you log in.',
    ),
    PasswordField(
      controller: _password,
      label: 'New password',
      hint: 'At least 8 characters',
      validator: validatePassword,
      onSubmitted: _savePassword,
    ),
    const SizedBox(height: 24),
    AppButton(
      label: 'Save new password',
      busy: _busy,
      onPressed: _savePassword,
    ),
  ];
}
