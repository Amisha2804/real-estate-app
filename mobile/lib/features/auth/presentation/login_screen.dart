import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../application/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'user1@estatehub.app');
  final _password = TextEditingController(text: 'Password123');
  final _phone = TextEditingController();
  bool _obscure = true;
  bool _otpMode = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submitPassword() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .login(email: _email.text.trim(), password: _password.text);
    if (ok && mounted) {
      final role = ref.read(authControllerProvider).user?.role ?? 'USER';
      context.go(Routes.homeFor(role));
    }
  }

  Future<void> _continueWithOtp() async {
    if (Validators.phone(_phone.text) != null) {
      _formKey.currentState!.validate();
      return;
    }
    final code = await ref.read(authControllerProvider.notifier).sendOtp(_phone.text.trim());
    if (!mounted) return;
    if (ref.read(authControllerProvider).error == null) {
      context.push('/otp', extra: {'phone': _phone.text.trim(), 'devCode': code});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: AppColors.error),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.maps_home_work_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 28),
                Text('Welcome back', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text('Sign in to continue your home search.',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 28),

                _methodToggle(theme),
                const SizedBox(height: 24),

                if (_otpMode) ...[
                  AppTextField(
                    controller: _phone,
                    label: 'Phone number',
                    hint: '+91 98765 43210',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: 'Send OTP',
                    icon: Icons.sms_outlined,
                    loading: auth.isSubmitting,
                    onPressed: _continueWithOtp,
                  ),
                ] else ...[
                  AppTextField(
                    controller: _email,
                    label: 'Email',
                    hint: 'you@example.com',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: _password,
                    label: 'Password',
                    hint: '••••••••',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                    validator: Validators.password,
                    suffix: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: 'Sign In',
                    loading: auth.isSubmitting,
                    onPressed: _submitPassword,
                  ),
                ],

                const SizedBox(height: 20),
                Center(
                  child: Text.rich(
                    TextSpan(
                      text: "Don't have an account?  ",
                      style: theme.textTheme.bodyMedium,
                      children: const [
                        TextSpan(
                          text: 'Sign up',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _methodToggle(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.dividerColor.withOpacity(.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _toggleChip('Password', !_otpMode, () => setState(() => _otpMode = false)),
          _toggleChip('OTP', _otpMode, () => setState(() => _otpMode = true)),
        ],
      ),
    );
  }

  Widget _toggleChip(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? Theme.of(context).cardColor : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: active
                ? [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 8)]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: active ? AppColors.primary : Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ),
      ),
    );
  }
}
