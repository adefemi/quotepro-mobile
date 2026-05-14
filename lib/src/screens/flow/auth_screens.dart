part of '../flow_screens.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _isGoogleSubmitting = false;
  bool _isDemoSubmitting = false;
  String? _error;

  Future<void> _continueWithGoogle() async {
    setState(() {
      _isGoogleSubmitting = true;
      _error = null;
    });
    try {
      final controller = ref.read(appFlowControllerProvider);
      await controller.signInWithGoogle();
      if (!mounted) return;
      context.go(controller.startupRoute);
    } on GoogleSignInFailure catch (error) {
      setState(() => _error = error.message);
    } on QuoteProApiException catch (error) {
      setState(() {
        _error = error.statusCode == 401
            ? 'Google sign-in could not be verified. Please try again.'
            : error.statusCode == 503
            ? 'Google sign-in is not configured on the server.'
            : 'Google sign-in failed. Please try again.';
      });
    } catch (_) {
      setState(() {
        _error =
            'Unable to reach QuotePro right now. Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isGoogleSubmitting = false);
      }
    }
  }

  Future<void> _startDemoFlow() async {
    setState(() {
      _isDemoSubmitting = true;
      _error = null;
    });
    try {
      final controller = ref.read(appFlowControllerProvider);
      await controller.signIn('demo');
      if (!mounted) return;
      context.push(controller.nextAuthRoute);
    } catch (_) {
      setState(() {
        _error =
            'Unable to start demo right now. Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isDemoSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phoneEnabled = ref
        .watch(featureFlagsProvider)
        .phoneVerificationEnabled;
    final tagline = phoneEnabled
        ? 'Build pro quotes in 60 seconds. Send via WhatsApp. Get paid before the job starts.'
        : 'Build pro quotes in 60 seconds. Sign in with Google to send via WhatsApp and get paid before the job starts.';

    return Scaffold(
      backgroundColor: _screenBg(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _TopProgress(current: 0, total: 3),
              const SizedBox(height: 22),
              const _AppChromeHeader(step: 'v1.0 · NG'),
              const Spacer(),
              Text('-- FOR HUSTLERS', style: _mono(context)),
              const SizedBox(height: 18),
              Text.rich(
                TextSpan(
                  text: 'Quote.\nSend.\n',
                  children: [
                    TextSpan(
                      text: 'Cash.',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: _accent(context),
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.displayLarge,
              ),
              const SizedBox(height: 20),
              Text(
                tagline,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _muted(context),
                  fontSize: 16.5 * _typeScale(context),
                  height: 1.35,
                ),
              ),
              const Spacer(flex: 2),
              const _WelcomeStats(),
              const SizedBox(height: 28),
              _AppButton(
                onPressed: _isGoogleSubmitting || _isDemoSubmitting
                    ? null
                    : _continueWithGoogle,
                label: _isGoogleSubmitting
                    ? 'CONNECTING...'
                    : 'CONTINUE WITH GOOGLE',
                icon: Icons.account_circle_outlined,
              ),
              const SizedBox(height: 12),
              _AppButton(
                onPressed: _isGoogleSubmitting || _isDemoSubmitting
                    ? null
                    : _startDemoFlow,
                label: _isDemoSubmitting ? 'STARTING...' : 'TRY DEMO',
                tone: _AppButtonTone.light,
                icon: Icons.arrow_forward,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: QuoteProColors.hotPink,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (phoneEnabled)
                Center(
                  child: InkWell(
                    onTap: () => context.push('/sign-in'),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Text.rich(
                        TextSpan(
                          text: 'Already have an account? ',
                          children: [
                            TextSpan(
                              text: 'Log in with phone',
                              style: TextStyle(color: _accent(context)),
                            ),
                          ],
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _muted(context),
                          fontSize: 12.5 * _typeScale(context),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  QuoteProBrand.poweredBy.toUpperCase(),
                  style: _mono(context, size: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isPinSubmitting = false;
  bool _isGoogleSubmitting = false;
  String? _error;

  Future<void> _continueWithGoogle() async {
    setState(() {
      _isGoogleSubmitting = true;
      _error = null;
    });
    try {
      final controller = ref.read(appFlowControllerProvider);
      await controller.signInWithGoogle();
      if (!mounted) return;
      context.go(controller.startupRoute);
    } on GoogleSignInFailure catch (error) {
      setState(() => _error = error.message);
    } on QuoteProApiException catch (error) {
      setState(() {
        _error = error.statusCode == 401
            ? 'Google sign-in could not be verified. Please try again.'
            : error.statusCode == 503
            ? 'Google sign-in is not configured on the server.'
            : 'Google sign-in failed. Please try again.';
      });
    } catch (_) {
      setState(() {
        _error =
            'Unable to reach QuotePro right now. Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isGoogleSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneEnabled = ref
        .watch(featureFlagsProvider)
        .phoneVerificationEnabled;

    return _FlowScaffold(
      title: 'Sign in',
      onBack: () => context.go('/welcome'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            phoneEnabled
                ? 'Log back in\nwith your PIN.'
                : 'Welcome back.\nSign in with Google.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            phoneEnabled
                ? 'Use the phone number you verified during signup and your 4-digit PIN. '
                      'You can also continue with Google if you signed up that way.'
                : 'Use the same Google account you signed up with to get back into your QuotePro workspace.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          if (phoneEnabled) ...[
            FormBuilder(
              key: _formKey,
              child: Column(
                children: [
                  FormBuilderTextField(
                    name: 'phone',
                    decoration: const InputDecoration(
                      labelText: 'PHONE NUMBER',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: FormBuilderValidators.required(),
                  ),
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'pin',
                    decoration: const InputDecoration(
                      labelText: '4-DIGIT PIN',
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.numeric(),
                      FormBuilderValidators.equalLength(4),
                    ]),
                  ),
                ],
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: QuoteProColors.hotPink),
            ),
          ],
          const SizedBox(height: 24),
          _AppButton(
            onPressed: _isGoogleSubmitting || _isPinSubmitting
                ? null
                : _continueWithGoogle,
            label: _isGoogleSubmitting
                ? 'CONNECTING...'
                : 'CONTINUE WITH GOOGLE',
            tone: phoneEnabled ? _AppButtonTone.light : _AppButtonTone.primary,
            icon: Icons.account_circle_outlined,
          ),
          const SizedBox(height: 24),
          _InfoCard(
            title: 'New to QuotePro?',
            body: phoneEnabled
                ? 'Use Continue with Google or Try Demo on the welcome screen to create your first quote, verify your phone, and set your login PIN.'
                : 'Use Continue with Google above, or hit Try Demo on the welcome screen to test the flow before you sign in.',
          ),
        ],
      ),
      footer: phoneEnabled
          ? _AppButton(
              onPressed: _isPinSubmitting || _isGoogleSubmitting
                  ? null
                  : () async {
                      if (!(_formKey.currentState?.saveAndValidate() ??
                          false)) {
                        return;
                      }

                      final values = _formKey.currentState!.value;
                      setState(() {
                        _isPinSubmitting = true;
                        _error = null;
                      });

                      try {
                        final controller = ref.read(appFlowControllerProvider);
                        await controller.loginWithPin(
                          phone: values['phone'] as String,
                          pin: values['pin'] as String,
                        );
                        if (!context.mounted) return;
                        context.go(controller.startupRoute);
                      } on QuoteProApiException catch (error) {
                        setState(() {
                          _error = error.statusCode == 401
                              ? 'We could not match that phone number and PIN.'
                              : 'Unable to log in right now. Please try again.';
                        });
                      } catch (_) {
                        setState(() {
                          _error =
                              'Unable to reach QuotePro right now. Check that the backend is running and try again.';
                        });
                      } finally {
                        if (mounted) {
                          setState(() => _isPinSubmitting = false);
                        }
                      }
                    },
              label: _isPinSubmitting ? 'CHECKING...' : 'LOG IN',
              icon: Icons.arrow_forward,
            )
          : null,
    );
  }
}
