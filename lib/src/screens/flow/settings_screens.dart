part of '../flow_screens.dart';

String _taxPercentLabel(double rate) {
  final percent = rate * 100;
  return percent == percent.roundToDouble()
      ? '${percent.toStringAsFixed(0)}%'
      : '${percent.toStringAsFixed(1)}%';
}

String _themeModeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };
}

class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appFlowControllerProvider);
    final profile = controller.profile;
    final accountPhone = profile.accountPhone ?? 'Not set';
    final vatLabel = _taxPercentLabel(controller.vatRate);
    final themeLabel = _themeModeLabel(controller.themeMode);

    return _FlowScaffold(
      title: 'SETTINGS',
      onBack: () => context.go('/me'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account\nsettings.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Manage account security, app preferences, and support details.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          _SettingsSection(
            title: 'Security',
            children: [
              if (controller.hasPin) ...[
                _SettingsActionTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change PIN'),
                  subtitle: const Text(
                    'Update the 4-digit PIN used for login',
                  ),
                  onTap: () => context.push(
                    '/account/pin?mode=change&returnTo=/settings',
                  ),
                ),
                const Divider(height: 1),
              ],
              if (controller.isGoogleLinked)
                _SettingsActionTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: const Text('Google account'),
                  subtitle: Text(
                    controller.profile.googleEmail ?? 'Linked',
                  ),
                  onTap: () => _showSettingsInfo(
                    context,
                    title: 'Google account',
                    body:
                        'You sign in with Google, so no PIN is needed. Manage this account from your Google settings.',
                  ),
                ),
              if (controller.isGoogleLinked) const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Account phone'),
                subtitle: Text(accountPhone),
                onTap: () => _showSettingsInfo(
                  context,
                  title: 'Account phone',
                  body:
                      'This is the verified phone number used for login. Phone number changes will be available after re-verification is added.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: 'Preferences',
            children: [
              _SettingsActionTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text('Currency and tax'),
                subtitle: Text('NGN · VAT $vatLabel'),
                onTap: () => _showTaxSettingsSheet(
                  context,
                  ref,
                  initialVatRate: controller.vatRate,
                ),
              ),
              const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.notifications_none),
                title: const Text('Notifications'),
                subtitle: const Text('Quote and payment alerts'),
                onTap: () => context.go('/notifications'),
              ),
              const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.contrast_outlined),
                title: const Text('Appearance'),
                subtitle: Text(themeLabel),
                onTap: () => _showAppearanceSettingsSheet(
                  context,
                  ref,
                  selectedThemeMode: controller.themeMode,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: 'Support & legal',
            children: [
              _SettingsActionTile(
                leading: const Icon(Icons.support_agent_outlined),
                title: const Text('Help & support'),
                subtitle: const Text('Get help with payments and quotes'),
                onTap: () => _showSettingsInfo(
                  context,
                  title: 'Help & support',
                  body:
                      'Support entry points will live here. For now, this screen confirms where payment and quote help belongs.',
                ),
              ),
              const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy policy'),
                subtitle: const Text('How QuotePro handles your data'),
                onTap: () => _showSettingsInfo(
                  context,
                  title: 'Privacy policy',
                  body:
                      'The privacy policy link can open here once the hosted legal page is ready.',
                ),
              ),
              const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms of service'),
                subtitle: const Text('QuotePro usage terms'),
                onTap: () => _showSettingsInfo(
                  context,
                  title: 'Terms of service',
                  body:
                      'The terms of service link can open here once the hosted legal page is ready.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: 'About',
            children: [
              _SettingsActionTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('QuotePro'),
                subtitle: const Text('Version ${QuoteProBrand.version}'),
                onTap: () => _showSettingsInfo(
                  context,
                  title: 'QuotePro',
                  body:
                      'Version ${QuoteProBrand.version}\n${QuoteProBrand.poweredBy}.',
                ),
              ),
              const Divider(height: 1),
              _SettingsActionTile(
                leading: const Icon(Icons.bolt_outlined),
                title: Text(QuoteProBrand.poweredBy),
                subtitle: const Text('Built and maintained by the Emicraft team'),
                onTap: () => _showSettingsInfo(
                  context,
                  title: QuoteProBrand.poweredBy,
                  body:
                      'QuotePro is designed and engineered by ${QuoteProBrand.owner}. We build software that helps Nigerian service businesses get paid faster.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              QuoteProBrand.poweredBy.toUpperCase(),
              style: _mono(context, size: 10),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final Widget title;
  final Widget subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(title.toUpperCase(), style: _mono(context)),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }
}

void _showSettingsInfo(
  BuildContext context, {
  required String title,
  required String body,
}) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(body, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 18),
            _AppButton(
              label: 'DONE',
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}

void _showTaxSettingsSheet(
  BuildContext context,
  WidgetRef ref, {
  required double initialVatRate,
}) {
  final formKey = GlobalKey<FormBuilderState>();
  final initialVatPercent = initialVatRate * 100;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Currency and tax',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              'Currency is fixed to NGN for now. Set the VAT rate used for new quote totals.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            FormBuilder(
              key: formKey,
              child: FormBuilderTextField(
                name: 'vatPercent',
                initialValue:
                    initialVatPercent == initialVatPercent.roundToDouble()
                    ? initialVatPercent.toStringAsFixed(0)
                    : initialVatPercent.toStringAsFixed(1),
                decoration: const InputDecoration(labelText: 'VAT RATE (%)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.numeric(),
                  FormBuilderValidators.min(0),
                  FormBuilderValidators.max(100),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            _AppButton(
              label: 'SAVE TAX INFO',
              icon: Icons.arrow_forward,
              onPressed: () {
                if (!(formKey.currentState?.saveAndValidate() ?? false)) {
                  return;
                }

                final value = formKey.currentState!.value['vatPercent'];
                final percent = double.parse(value as String);
                ref.read(appFlowControllerProvider).setVatRate(percent / 100);
                Navigator.of(sheetContext).pop();
              },
            ),
          ],
        ),
      );
    },
  );
}

void _showAppearanceSettingsSheet(
  BuildContext context,
  WidgetRef ref, {
  required ThemeMode selectedThemeMode,
}) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) {
      Widget option(ThemeMode mode, IconData icon) {
        final selected = selectedThemeMode == mode;
        return ListTile(
          leading: Icon(icon),
          title: Text(_themeModeLabel(mode)),
          subtitle: Text(switch (mode) {
            ThemeMode.system => 'Follow your device setting',
            ThemeMode.light => 'Always use light mode',
            ThemeMode.dark => 'Always use dark mode',
          }),
          trailing: Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          onTap: () {
            ref.read(appFlowControllerProvider).setThemeMode(mode);
            Navigator.of(sheetContext).pop();
          },
        );
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(
              'Choose how QuotePro should look on this device.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  option(ThemeMode.system, Icons.settings_suggest_outlined),
                  const Divider(height: 1),
                  option(ThemeMode.light, Icons.light_mode_outlined),
                  const Divider(height: 1),
                  option(ThemeMode.dark, Icons.dark_mode_outlined),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
