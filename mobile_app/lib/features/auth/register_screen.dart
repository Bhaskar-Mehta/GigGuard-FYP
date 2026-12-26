import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

/// Sign up in two steps: 1) name, email and password, 2) "Set up your plan"
/// (design screen 7). The account is created at the end of step 2.
class RegisterScreen extends StatefulWidget {
  final ApiClient api;
  const RegisterScreen({super.key, required this.api});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _workTypes = [
    'Freelance design',
    'Ride-share',
    'Delivery',
    'Other',
  ];

  final _accountForm = GlobalKey<FormState>();
  final _planForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _lowBalance = TextEditingController(text: '7,000');
  int _step = 1;
  double _taxRate = 10;
  String _workType = _workTypes.first;
  bool _pushNotifications = true;
  bool _weeklySummary = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _lowBalance.dispose();
    super.dispose();
  }

  void _continue() {
    if (_accountForm.currentState!.validate()) setState(() => _step = 2);
  }

  void _back() {
    if (_step == 1) {
      Navigator.pop(context);
    } else {
      setState(() {
        _step = 1;
        _error = null;
      });
    }
  }

  Future<void> _register() async {
    if (_busy || !_planForm.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    try {
      await widget.api.post('/auth/register', {
        'full_name': _name.text.trim(),
        'email': email,
        'password': _password.text,
        'tax_rate': _taxRate.round(),
      });
      // The backend has no fields for these yet, so they stay on the device.
      final settings = widget.api.settings
        ..lowBalanceLimit = cleanAmount(_lowBalance.text)
        ..workType = _workType
        ..pushNotifications = _pushNotifications
        ..weeklySummary = _weeklySummary;
      await settings.save();
      if (mounted) Navigator.pop(context, email); // back to login
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 1 || _busy,
      // The phone's back button on step 2 goes to step 1.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            key: ValueKey(_step), // start each step at the top
            padding: pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackHeader(
                  onBack: _back,
                  trailing: SectionLabel('Step $_step of 2'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _progress(done: true),
                    const SizedBox(width: 6),
                    _progress(done: _step == 2),
                  ],
                ),
                const SizedBox(height: 18),
                if (_step == 1) ..._accountStep() else ..._planStep(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progress({required bool done}) => Expanded(
    child: Container(
      height: 4,
      decoration: BoxDecoration(
        color: done ? AppColors.green : AppColors.segment,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );

  Widget _intro(String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(text, style: inter(13, color: AppColors.muted, height: 1.45)),
  );

  // ---------- Step 1 ----------

  List<Widget> _accountStep() {
    return [
      Text('Create your account', style: lora(28)),
      _intro('Your name, email and a password. Next you set up your plan.'),
      Form(
        key: _accountForm,
        child: Column(
          children: [
            LabeledField(
              'Full name',
              child: TextFormField(
                key: const Key('full_name'),
                controller: _name,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                style: inter(14.5),
                decoration: const InputDecoration(counterText: ''),
                validator: (text) =>
                    (text ?? '').trim().isEmpty ? 'Enter your name' : null,
              ),
            ),
            LabeledField(
              'Email',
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
            LabeledField(
              'Password',
              child: TextFormField(
                key: const Key('password'),
                controller: _password,
                obscureText: true,
                onFieldSubmitted: (_) => _continue(),
                style: inter(14.5, spacing: 3),
                decoration: InputDecoration(
                  hintText: 'At least 8 characters',
                  hintStyle: inter(14.5, color: AppColors.faint),
                ),
                validator: validatePassword,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      AppButton(label: 'Continue', onPressed: _continue),
    ];
  }

  // ---------- Step 2 ----------

  List<Widget> _planStep() {
    final small = inter(11.5, color: AppColors.muted);
    return [
      Text('Set up your plan', style: lora(28)),
      _intro(
        'GigGuard uses these to plan your money. You can change these later.',
      ),
      if (_error != null) ErrorBox(_error!),
      AppCard(
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(child: SectionLabel('Tax to set aside')),
                Text('${_taxRate.round()}%', style: lora(24)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 28,
              child: Slider(
                padding: EdgeInsets.zero,
                value: _taxRate,
                max: 30,
                divisions: 30,
                onChanged: (value) => setState(() => _taxRate = value),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0%', style: small),
                Text('A suggestion, not official tax advice', style: small),
                Text('30%', style: small),
              ],
            ),
          ],
        ),
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            const SectionLabel('Warn me if my balance falls below'),
            const SizedBox(height: 12),
            Form(
              key: _planForm,
              child: TextFormField(
                key: const Key('low_balance'),
                controller: _lowBalance,
                keyboardType: TextInputType.number,
                inputFormatters: [MoneyInputFormatter()],
                style: inter(14.5, weight: semiBold),
                decoration: InputDecoration(
                  prefixIconConstraints: const BoxConstraints(),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, right: 4),
                    child: Text('Rs', style: inter(14.5, weight: semiBold)),
                  ),
                  suffixIconConstraints: const BoxConstraints(),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Text(
                      'NPR',
                      style: inter(13, color: AppColors.muted),
                    ),
                  ),
                ),
                validator: validateAmount,
              ),
            ),
          ],
        ),
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            const SectionLabel('Main type of work'),
            const SizedBox(height: 13),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final type in _workTypes) _workChip(type)],
            ),
          ],
        ),
      ),
      AppCard.rows(
        rows: [
          ListRow.text(
            title: 'Push notifications',
            subtitle: 'Alerts for lean weeks and unusual spending',
            trailing: AppSwitch(
              value: _pushNotifications,
              onChanged: (value) => setState(() => _pushNotifications = value),
            ),
          ),
          ListRow.text(
            title: 'Weekly summary',
            subtitle: 'Every Sunday morning',
            trailing: AppSwitch(
              value: _weeklySummary,
              onChanged: (value) => setState(() => _weeklySummary = value),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      AppButton(label: 'Finish setup', busy: _busy, onPressed: _register),
    ];
  }

  Widget _workChip(String type) {
    final selected = type == _workType;
    return GestureDetector(
      onTap: () => setState(() => _workType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.line,
          ),
        ),
        child: Text(
          type,
          style: inter(
            12.5,
            weight: semiBold,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
