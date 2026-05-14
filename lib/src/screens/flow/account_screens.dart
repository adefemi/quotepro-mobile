part of '../flow_screens.dart';

class PayoutSetupScreen extends ConsumerStatefulWidget {
  const PayoutSetupScreen({super.key});

  @override
  ConsumerState<PayoutSetupScreen> createState() => _PayoutSetupScreenState();
}

class _PayoutSetupScreenState extends ConsumerState<PayoutSetupScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  late Future<List<PayoutBank>> _banksFuture;
  List<PayoutBank> _banks = const [];

  @override
  void initState() {
    super.initState();
    _banksFuture = ref.read(appFlowControllerProvider).loadPayoutBanks().then((
      banks,
    ) {
      if (mounted) {
        setState(() => _banks = banks);
      }
      return banks;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(appFlowControllerProvider).profile;

    return _FlowScaffold(
      title: 'PAYOUT',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connect payout\nbefore sending.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'This step appears only because you chose to collect a deposit online.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FutureBuilder<List<PayoutBank>>(
            future: _banksFuture,
            builder: (context, snapshot) {
              return FormBuilder(
                key: _formKey,
                child: _PayoutAccountFields(
                  banks: _banks,
                  initialBankName: profile.payoutBankName,
                  isLoading:
                      snapshot.connectionState == ConnectionState.waiting,
                  errorText: snapshot.hasError
                      ? 'Unable to load Paystack banks. Please try again.'
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          const _InfoCard(
            title: 'Verified by Paystack',
            body:
                'Choose your bank and enter the full 10-digit account number so Paystack can confirm the account name before payouts are enabled.',
          ),
        ],
      ),
      footer: _AppButton(
        onPressed: _banks.isEmpty
            ? null
            : () async {
                if (_formKey.currentState?.saveAndValidate() ?? false) {
                  final values = _formKey.currentState!.value;
                  final bankCode = values['bankCode'] as String;
                  final bank = _payoutBankForCode(_banks, bankCode);
                  await ref
                      .read(appFlowControllerProvider)
                      .savePayout(
                        bankName: bank.name,
                        bankCode: bank.code,
                        accountNumber: values['accountNumber'] as String,
                      );
                  if (!context.mounted) return;
                  context.push('/quotes/send');
                }
              },
        label: 'SAVE PAYOUT ACCOUNT',
        icon: Icons.arrow_forward,
      ),
    );
  }
}

class _PayoutAccountFields extends ConsumerStatefulWidget {
  const _PayoutAccountFields({
    required this.banks,
    this.initialBankName,
    this.isLoading = false,
    this.errorText,
  });

  final List<PayoutBank> banks;
  final String? initialBankName;
  final bool isLoading;
  final String? errorText;

  @override
  ConsumerState<_PayoutAccountFields> createState() =>
      _PayoutAccountFieldsState();
}

class _PayoutAccountFieldsState extends ConsumerState<_PayoutAccountFields> {
  String? _bankCode;
  String _accountNumber = '';
  String? _accountName;
  String? _resolveError;
  bool _isResolving = false;
  int _resolveRequestId = 0;

  @override
  void initState() {
    super.initState();
    _bankCode = _payoutBankCodeForName(widget.banks, widget.initialBankName);
  }

  @override
  void didUpdateWidget(covariant _PayoutAccountFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_bankCode == null && widget.banks != oldWidget.banks) {
      _bankCode = _payoutBankCodeForName(widget.banks, widget.initialBankName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialBankCode = _payoutBankCodeForName(
      widget.banks,
      widget.initialBankName,
    );

    return Column(
      children: [
        FormBuilderField<String>(
          name: 'bankCode',
          initialValue: initialBankCode,
          validator: FormBuilderValidators.required(),
          builder: (field) {
            final selectedBank = _selectedPayoutBank(
              widget.banks,
              field.value ?? _bankCode,
            );
            return InkWell(
              onTap: widget.banks.isEmpty
                  ? null
                  : () async {
                      final selectedCode = await _showPayoutBankPicker(
                        context,
                        widget.banks,
                      );
                      if (selectedCode == null) {
                        return;
                      }
                      field.didChange(selectedCode);
                      setState(() {
                        _bankCode = selectedCode;
                        _clearResolvedAccount();
                      });
                      _resolveIfReady();
                    },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: widget.isLoading
                      ? 'LOADING PAYSTACK BANKS'
                      : 'PAYOUT BANK',
                  errorText: field.errorText ?? widget.errorText,
                  enabled: widget.banks.isNotEmpty,
                  suffixIcon: const Icon(Icons.search),
                ),
                isEmpty: selectedBank == null,
                child: Text(selectedBank?.name ?? ''),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        FormBuilderTextField(
          name: 'accountNumber',
          decoration: const InputDecoration(labelText: 'ACCOUNT NUMBER'),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: (value) {
            setState(() {
              _accountNumber = value?.trim() ?? '';
              _clearResolvedAccount();
            });
            _resolveIfReady();
          },
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(),
            FormBuilderValidators.numeric(),
            FormBuilderValidators.equalLength(10),
            (_) {
              if (_resolveError != null) {
                return _resolveError;
              }
              if (_bankCode != null && _accountNumber.length == 10) {
                if (_isResolving || _accountName == null) {
                  return 'Resolve account name first.';
                }
              }
              return null;
            },
          ]),
        ),
        if (_isResolving || _accountName != null || _resolveError != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: _ResolvedPayoutAccountStatus(
              isResolving: _isResolving,
              accountName: _accountName,
              errorText: _resolveError,
            ),
          ),
        ],
      ],
    );
  }

  void _clearResolvedAccount() {
    _resolveRequestId++;
    _accountName = null;
    _resolveError = null;
    _isResolving = false;
  }

  Future<void> _resolveIfReady() async {
    final bankCode = _bankCode;
    final accountNumber = _accountNumber;
    if (bankCode == null || accountNumber.length != 10) {
      return;
    }

    final requestId = ++_resolveRequestId;
    setState(() {
      _isResolving = true;
      _resolveError = null;
    });

    try {
      final resolved = await ref
          .read(appFlowControllerProvider)
          .resolvePayoutAccount(
            bankCode: bankCode,
            accountNumber: accountNumber,
          );
      if (!mounted || requestId != _resolveRequestId) {
        return;
      }
      setState(() {
        _accountName = resolved.accountName;
        _isResolving = false;
      });
    } catch (_) {
      if (!mounted || requestId != _resolveRequestId) {
        return;
      }
      setState(() {
        _resolveError =
            'Unable to resolve account name. Check bank and number.';
        _isResolving = false;
      });
    }
  }
}

Future<String?> _showPayoutBankPicker(
  BuildContext context,
  List<PayoutBank> banks,
) async {
  final selectedBank = await showModalBottomSheet<PayoutBank>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PayoutBankPickerSheet(banks: banks),
  );

  return selectedBank?.code;
}

class _ResolvedPayoutAccountStatus extends StatelessWidget {
  const _ResolvedPayoutAccountStatus({
    required this.isResolving,
    required this.accountName,
    required this.errorText,
  });

  final bool isResolving;
  final String? accountName;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final color = errorText == null ? _muted(context) : Colors.redAccent;
    final text = isResolving
        ? 'Resolving account name...'
        : errorText ?? 'Account name: $accountName';

    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
    );
  }
}

class _PayoutBankPickerSheet extends StatefulWidget {
  const _PayoutBankPickerSheet({required this.banks});

  final List<PayoutBank> banks;

  @override
  State<_PayoutBankPickerSheet> createState() => _PayoutBankPickerSheetState();
}

class _PayoutBankPickerSheetState extends State<_PayoutBankPickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredBanks = query.isEmpty
        ? widget.banks
        : widget.banks
              .where(
                (bank) =>
                    bank.name.toLowerCase().contains(query) ||
                    bank.code.contains(query),
              )
              .toList();

    return FractionallySizedBox(
      heightFactor: 0.82,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select payout bank',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'SEARCH BANKS',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filteredBanks.isEmpty
                  ? Center(
                      child: Text(
                        'No bank found',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredBanks.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final bank = filteredBanks[index];
                        return ListTile(
                          title: Text(bank.name),
                          onTap: () => Navigator.of(context).pop(bank),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String? _payoutBankCodeForName(List<PayoutBank> banks, String? bankName) {
  if (bankName == null) {
    return null;
  }
  for (final bank in banks) {
    if (bank.name == bankName) {
      return bank.code;
    }
  }
  return null;
}

PayoutBank _payoutBankForCode(List<PayoutBank> banks, String bankCode) {
  return banks.firstWhere((bank) => bank.code == bankCode);
}

PayoutBank? _selectedPayoutBank(List<PayoutBank> banks, String? bankCode) {
  if (bankCode == null) {
    return null;
  }
  for (final bank in banks) {
    if (bank.code == bankCode) {
      return bank;
    }
  }
  return null;
}

class AccountPhoneScreen extends ConsumerStatefulWidget {
  const AccountPhoneScreen({super.key});

  @override
  ConsumerState<AccountPhoneScreen> createState() => _AccountPhoneScreenState();
}

class _AccountPhoneScreenState extends ConsumerState<AccountPhoneScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isSubmitting = false;
  String? _error;
  String? _devCode;
  bool _devCodeDelivered = false;

  Future<void> _handleSubmit({required bool isOtpStep}) async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      return;
    }

    final values = _formKey.currentState!.value;
    final controller = ref.read(appFlowControllerProvider);

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      if (!isOtpStep) {
        final result = await controller.startPhoneOtp(values['phone'] as String);
        if (!mounted) return;
        setState(() {
          _devCode = result.code;
          _devCodeDelivered = result.delivered;
        });
        return;
      }

      await controller.verifyPhoneOtp(values['otp'] as String);
      if (!mounted) return;
      context.go(controller.nextAccountRoute);
    } on QuoteProApiException catch (error) {
      setState(() {
        if (error.statusCode == 503) {
          _error =
              'We could not send the WhatsApp OTP right now. Please try again shortly.';
        } else if (error.statusCode == 400) {
          _error = isOtpStep
              ? 'That code is invalid or expired. Send a new code and try again.'
              : 'That phone number is invalid.';
        } else {
          _error = 'Something went wrong. Please try again.';
        }
      });
    } catch (_) {
      setState(() {
        _error =
            'Unable to reach QuotePro right now. Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final isOtpStep = controller.pendingPhone != null;
    final depositAccount = controller.draft.collectDeposit;

    return _FlowScaffold(
      title: 'ACCOUNT',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            depositAccount
                ? 'Create account\nto collect payment.'
                : 'Create account\nto manage this quote.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            depositAccount
                ? 'Online deposits need a verified phone account so payouts and tracking are attached to you.'
                : 'We need a verified phone account before you can manage this order or create more quotes.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'phone',
                  initialValue:
                      controller.pendingPhone ??
                      controller.profile.customerPhone,
                  enabled: !isOtpStep,
                  decoration: const InputDecoration(
                    labelText: 'WHATSAPP PHONE NUMBER',
                    hintText: '+234 800 000 0000',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.minLength(7),
                  ]),
                ),
                if (isOtpStep) ...[
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'otp',
                    decoration: const InputDecoration(
                      labelText: '6-DIGIT CODE FROM WHATSAPP',
                    ),
                    keyboardType: TextInputType.number,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.numeric(),
                      FormBuilderValidators.equalLength(6),
                    ]),
                  ),
                ],
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: QuoteProColors.hotPink),
            ),
          ],
          const SizedBox(height: 18),
          if (isOtpStep)
            _InfoCard(
              title: _devCodeDelivered
                  ? 'Check WhatsApp'
                  : _devCode != null
                  ? 'Dev code (delivery off)'
                  : 'Sending via WhatsApp',
              body: _devCode != null
                  ? 'OTP delivery is disabled on this server. Use code $_devCode for verification.'
                  : 'We sent a 6-digit verification code to ${controller.pendingPhone}. '
                        'It can take a few seconds to arrive.',
            )
          else
            const _InfoCard(
              title: 'Why WhatsApp?',
              body:
                  'We send the verification code via WhatsApp. Make sure you can open the WhatsApp number you enter.',
            ),
          if (isOtpStep) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () async {
                      setState(() {
                        _devCode = null;
                        _devCodeDelivered = false;
                      });
                      await _handleSubmit(isOtpStep: false);
                    },
              child: const Text('Send a new code'),
            ),
          ],
        ],
      ),
      footer: _AppButton(
        onPressed: _isSubmitting ? null : () => _handleSubmit(isOtpStep: isOtpStep),
        label: _isSubmitting
            ? (isOtpStep ? 'VERIFYING...' : 'SENDING...')
            : (isOtpStep ? 'VERIFY ACCOUNT' : 'SEND CODE ON WHATSAPP'),
        icon: Icons.arrow_forward,
      ),
    );
  }
}

class AccountPinScreen extends ConsumerStatefulWidget {
  const AccountPinScreen({
    this.returnTo,
    this.isChangingPin = false,
    super.key,
  });

  final String? returnTo;
  final bool isChangingPin;

  @override
  ConsumerState<AccountPinScreen> createState() => _AccountPinScreenState();
}

class _AccountPinScreenState extends ConsumerState<AccountPinScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isSubmitting = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return _FlowScaffold(
      title: 'ACCOUNT',
      onBack: widget.returnTo == null
          ? null
          : () => context.go(widget.returnTo!),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isChangingPin
                ? 'Change your\nlogin PIN.'
                : 'Set your\nlogin PIN.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            widget.isChangingPin
                ? 'Choose a new 4-digit PIN for future phone logins.'
                : 'You will use this 4-digit PIN with your phone number when you return.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'pin',
                  decoration: const InputDecoration(labelText: '4-DIGIT PIN'),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.numeric(),
                    FormBuilderValidators.equalLength(4),
                  ]),
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'confirmPin',
                  decoration: const InputDecoration(labelText: 'CONFIRM PIN'),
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
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: QuoteProColors.hotPink),
            ),
          ],
          const SizedBox(height: 18),
          const _InfoCard(
            title: 'Keep it private',
            body:
                'Choose a PIN you can remember. We will ask for it only when you need a fresh login session.',
          ),
        ],
      ),
      footer: _AppButton(
        onPressed: _isSubmitting
            ? null
            : () async {
                if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
                  return;
                }

                final values = _formKey.currentState!.value;
                final pin = values['pin'] as String;
                if (pin != values['confirmPin']) {
                  setState(() => _error = 'PINs do not match.');
                  return;
                }

                setState(() {
                  _isSubmitting = true;
                  _error = null;
                });

                try {
                  final controller = ref.read(appFlowControllerProvider);
                  await controller.setAccountPin(pin);
                  if (!context.mounted) return;
                  context.go(widget.returnTo ?? controller.nextAccountRoute);
                } on QuoteProApiException {
                  setState(() {
                    _error = 'Unable to save your PIN. Please try again.';
                  });
                } catch (_) {
                  setState(() {
                    _error =
                        'Unable to reach QuotePro right now. Check that the backend is running and try again.';
                  });
                } finally {
                  if (mounted) {
                    setState(() => _isSubmitting = false);
                  }
                }
              },
        label: _isSubmitting ? 'SAVING...' : 'SAVE PIN',
        icon: Icons.arrow_forward,
      ),
    );
  }
}
