part of '../flow_screens.dart';

const _defaultClientWebBaseUrl = 'https://client.quotepro.cloud';

String _quotePublicUrl(String quoteRef) {
  final configuredBaseUrl = AppEnv.clientUrl;
  final baseUrl =
      (configuredBaseUrl.isNotEmpty
              ? configuredBaseUrl
              : _defaultClientWebBaseUrl)
          .replaceFirst(RegExp(r'/$'), '');
  return '$baseUrl/q/${Uri.encodeComponent(quoteRef)}';
}

class NewQuoteScreen extends ConsumerStatefulWidget {
  const NewQuoteScreen({super.key, this.returnTo, this.mode});

  final String? returnTo;
  final String? mode;

  @override
  ConsumerState<NewQuoteScreen> createState() => _NewQuoteScreenState();
}

class _NewQuoteScreenState extends ConsumerState<NewQuoteScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final draft = controller.draft;
    final activeCompany = controller.activeCompany;
    final isManual = widget.mode == 'manual';
    final useOnboardingDefaults =
        !isManual &&
        (widget.returnTo == null || widget.returnTo!.isEmpty) &&
        draft.customerName.isEmpty &&
        draft.prompt.isEmpty;
    String? initialText(String value, String onboardingDefault) {
      if (value.isNotEmpty) return value;
      return useOnboardingDefaults ? onboardingDefault : null;
    }

    String? hintText(String value) => useOnboardingDefaults ? null : value;
    final addCompanyReturnTo = Uri.encodeComponent(
      isManual
          ? '/quotes/new?mode=manual${widget.returnTo == null || widget.returnTo!.isEmpty ? '' : '&returnTo=${Uri.encodeComponent(widget.returnTo!)}'}'
          : '/quotes/new${widget.returnTo == null || widget.returnTo!.isEmpty ? '' : '?returnTo=${Uri.encodeComponent(widget.returnTo!)}'}',
    );

    return _FlowScaffold(
      title: 'NEW QUOTE · DRAFT',
      progressIndex: 2,
      onBack: () {
        if (context.canPop()) {
          context.pop();
          return;
        }

        final returnTo = widget.returnTo;
        context.go(
          returnTo == null || returnTo.isEmpty
              ? controller.hasAccount || controller.quoteSent
                    ? '/home'
                    : '/business-basics'
              : returnTo,
        );
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroCard(
            eyebrow: isManual ? 'MANUAL QUOTE' : 'AI ASSIST · BETA',
            title: isManual ? 'Enter quote\ndetails.' : 'Describe\nthe job.',
            body: isManual
                ? 'Add the client and job details, then edit line items yourself.'
                : 'Type, paste a WhatsApp chat, or speak it. We\'ll build the quote.',
          ),
          const SizedBox(height: 16),
          _CompanySelectorCard(
            activeCompanyName: activeCompany?.businessName.isEmpty ?? true
                ? 'Select a company'
                : activeCompany!.businessName,
            activeCompanySubtitle: activeCompany?.serviceLine ?? '',
            companies: controller.companies,
            onSelect: controller.selectCompany,
            onAdd: () =>
                context.push('/companies/new?returnTo=$addCompanyReturnTo'),
          ),
          const SizedBox(height: 16),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'customerName',
                  initialValue: initialText(
                    draft.customerName,
                    'Adunni Okafor',
                  ),
                  decoration: InputDecoration(
                    labelText: 'CUSTOMER',
                    hintText: hintText('Customer name'),
                  ),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'customerPhone',
                  initialValue: initialText(
                    draft.customerPhone,
                    '+234 807 512 3391',
                  ),
                  decoration: InputDecoration(
                    labelText: 'CUSTOMER PHONE',
                    hintText: hintText('+234 800 000 0000'),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'customerLocation',
                  initialValue: initialText(
                    draft.customerLocation,
                    'Lekki Phase 1, Lagos',
                  ),
                  decoration: InputDecoration(
                    labelText: 'LOCATION',
                    hintText: hintText('Customer location'),
                  ),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'prompt',
                  initialValue: isManual
                      ? (draft.jobTitle.isEmpty ? null : draft.jobTitle)
                      : draft.prompt.isEmpty
                      ? useOnboardingDefaults
                            ? 'Adunni Okafor in Lekki Phase 1. Full bathroom re-piping - 2 sinks, 1 bathtub, 1 shower. Replace old copper with PPR. Job starts Monday, about 3 days, 2 plumbers.'
                            : null
                      : draft.prompt,
                  maxLines: isManual ? 1 : 6,
                  decoration: InputDecoration(
                    labelText: isManual
                        ? 'QUOTE TITLE (OPTIONAL)'
                        : 'JOB DESCRIPTION',
                    hintText: isManual
                        ? 'e.g. Bathroom re-piping'
                        : hintText('Describe the job for AI to draft'),
                    alignLabelWithHint: !isManual,
                  ),
                  validator: isManual ? null : FormBuilderValidators.required(),
                ),
              ],
            ),
          ),
          if (!isManual) ...[
            const SizedBox(height: 18),
            Text('-- OR START FROM', style: _mono(context)),
            const SizedBox(height: 12),
            _StarterTile(
              title: 'Template: Bathroom re-piping',
              subtitle: '8 items · 50% deposit',
              onTap: () async {
                await controller.seedFromTemplate();
                if (!context.mounted) return;
                context.push('/quotes/preview');
              },
            ),
            const SizedBox(height: 10),
            _StarterTile(
              title: 'Last quote to Adunni',
              subtitle: 'Duplicate and edit',
              onTap: () async {
                await controller.seedFromLastQuote();
                if (!context.mounted) return;
                context.push('/quotes/preview');
              },
            ),
            const SizedBox(height: 10),
            _StarterTile(
              title: 'Record voice note · Coming soon',
              subtitle: 'Voice-to-quote capture is not available yet.',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Voice note quotes are coming soon.'),
                  ),
                );
              },
            ),
          ],
        ],
      ),
      footer: _AppButton(
        onPressed: _isGenerating
            ? null
            : () async {
                if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
                  return;
                }

                setState(() => _isGenerating = true);
                final values = _formKey.currentState!.value;

                try {
                  if (isManual) {
                    await controller.createManualDraft(
                      customerName: values['customerName'] as String,
                      customerPhone: (values['customerPhone'] as String?) ?? '',
                      customerLocation: values['customerLocation'] as String,
                      prompt: (values['prompt'] as String?) ?? '',
                    );
                  } else {
                    await controller.createDraft(
                      customerName: values['customerName'] as String,
                      customerPhone: (values['customerPhone'] as String?) ?? '',
                      customerLocation: values['customerLocation'] as String,
                      prompt: (values['prompt'] as String?) ?? '',
                    );
                  }
                  if (!context.mounted) return;
                  context.push(
                    isManual
                        ? '/quotes/preview?mode=manual'
                        : '/quotes/preview',
                  );
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Could not generate quote. Check your connection and try again.',
                      ),
                    ),
                  );
                } finally {
                  if (mounted) {
                    setState(() => _isGenerating = false);
                  }
                }
              },
        label: _isGenerating
            ? isManual
                  ? 'CREATING DRAFT...'
                  : 'GENERATING QUOTE...'
            : isManual
            ? 'CREATE MANUAL QUOTE'
            : 'GENERATE QUOTE',
        icon: _isGenerating
            ? Icons.hourglass_top
            : isManual
            ? Icons.edit_note
            : Icons.auto_awesome,
      ),
    );
  }
}

class _CompanySelectorCard extends StatelessWidget {
  const _CompanySelectorCard({
    required this.activeCompanyName,
    required this.activeCompanySubtitle,
    required this.companies,
    required this.onSelect,
    required this.onAdd,
  });

  final String activeCompanyName;
  final String activeCompanySubtitle;
  final List<CompanyProfile> companies;
  final ValueChanged<String> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('QUOTE COMPANY', style: _mono(context, size: 9.5)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeCompanyName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (activeCompanySubtitle.isNotEmpty)
                        Text(activeCompanySubtitle),
                    ],
                  ),
                ),
                _AppIconButton(
                  icon: Icons.add_business_outlined,
                  onPressed: onAdd,
                  size: 38,
                ),
              ],
            ),
            if (companies.length > 1) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final company in companies)
                    ChoiceChip(
                      label: Text(company.businessName),
                      selected: company.businessName == activeCompanyName,
                      onSelected: (_) => onSelect(company.id),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class QuotePreviewScreen extends ConsumerStatefulWidget {
  const QuotePreviewScreen({super.key, this.startInManualMode = false});

  final bool startInManualMode;

  @override
  ConsumerState<QuotePreviewScreen> createState() => _QuotePreviewScreenState();
}

class _QuotePreviewScreenState extends ConsumerState<QuotePreviewScreen> {
  late bool _manualEditing = widget.startInManualMode;
  bool _isPreparingEdit = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final draft = controller.draft;
    final displayDraft = _draftWithActiveCompanyBranding(controller, draft);
    final canSend = draft.items.isNotEmpty && draft.totalAmount > 0;

    return _FlowScaffold(
      title: 'NEW QUOTE · DRAFT',
      leadingIcon: Icons.close,
      onBack: () {
        if (context.canPop()) {
          context.pop();
          return;
        }
        context.go('/quotes/new');
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuotePaperCard(
            draft: displayDraft,
            manualEditing: _manualEditing,
            onEdit: () => _showQuoteEditFlowSheet(context),
            onEditLine: (item) => _showLineItemEditor(context, ref, item),
            onAddLine: () => _showLineItemEditor(context, ref),
          ),
          if (_manualEditing) ...[
            const SizedBox(height: 10),
            Text(
              'Manual edit mode: tap any line to edit it.',
              style: _mono(context, color: _muted(context)),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile.adaptive(
              value: draft.collectDeposit,
              activeTrackColor: _accent(context).withValues(alpha: 0.24),
              activeThumbColor: _accent(context),
              onChanged: (value) =>
                  unawaited(controller.setCollectDeposit(value)),
              title: const Text('Collect a 50% deposit with this quote'),
              subtitle: Text(
                draft.collectDeposit
                    ? 'Deposit due on accept: ${_naira(draft.depositAmount)}'
                    : 'Send the quote without taking a payment online yet.',
              ),
            ),
          ),
        ],
      ),
      footer: _AppButton(
        onPressed: () {
          if (!canSend) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Add at least one priced line item first.'),
              ),
            );
            return;
          }

          final nextRoute = controller.nextSendRoute;
          if (nextRoute == '/quotes/send') {
            _showSendQuoteSheet(context, ref);
            return;
          }

          context.push(nextRoute);
        },
        label:
            'SEND TO ${draft.customerName.isEmpty ? 'CUSTOMER' : draft.customerName.toUpperCase()}',
        icon: Icons.arrow_forward,
      ),
    );
  }

  Future<void> _showQuoteEditFlowSheet(BuildContext context) async {
    if (_isPreparingEdit) return;
    setState(() => _isPreparingEdit = true);
    try {
      await ref.read(appFlowControllerProvider).ensureEditableDraft();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not prepare quote for editing.')),
      );
      return;
    } finally {
      if (mounted) {
        setState(() => _isPreparingEdit = false);
      }
    }

    if (!context.mounted) return;
    final choice = await showModalBottomSheet<_QuoteEditFlow>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How do you want to edit?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.auto_awesome),
                  title: const Text('AI rewrite'),
                  subtitle: const Text(
                    'Regenerate the full quote from the prompt.',
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_QuoteEditFlow.ai),
                ),
                ListTile(
                  leading: const Icon(Icons.add_comment_outlined),
                  title: const Text('Add new info with AI'),
                  subtitle: const Text(
                    'Keep current line items and apply the new details.',
                  ),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_QuoteEditFlow.aiAdditionalInfo),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_note),
                  title: const Text('Manual edit'),
                  subtitle: const Text('Edit quote line items yourself.'),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_QuoteEditFlow.manual),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!context.mounted || choice == null) return;
    switch (choice) {
      case _QuoteEditFlow.ai:
        ref.read(appFlowControllerProvider).beginAiQuoteEdit();
        context.push(
          '/quotes/new?returnTo=${Uri.encodeComponent('/quotes/preview')}',
        );
      case _QuoteEditFlow.aiAdditionalInfo:
        final additionalInfo = await _showAiAdditionalInfoSheet(context);
        if (!context.mounted || additionalInfo == null) return;
        setState(() => _isPreparingEdit = true);
        try {
          await ref
              .read(appFlowControllerProvider)
              .applyAdditionalInfoToDraft(additionalInfo);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('New info applied to quote.')),
          );
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not apply the new info.')),
          );
        } finally {
          if (mounted) {
            setState(() => _isPreparingEdit = false);
          }
        }
      case _QuoteEditFlow.manual:
        setState(() => _manualEditing = true);
    }
  }
}

enum _QuoteEditFlow { ai, aiAdditionalInfo, manual }

Future<String?> _showAiAdditionalInfoSheet(BuildContext context) {
  final controller = TextEditingController();

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          4,
          18,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 18,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add new info with AI',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Describe only what changed. Existing line items will be preserved unless the new info requires an update.',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 4,
                maxLines: 7,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'NEW INFORMATION',
                  hintText:
                      'Example: Add one extra sink and replace the old mixer tap.',
                ),
              ),
              const SizedBox(height: 14),
              _AppButton(
                onPressed: () {
                  final value = controller.text.trim();
                  if (value.isEmpty) {
                    return;
                  }
                  Navigator.of(sheetContext).pop(value);
                },
                label: 'Apply new info',
                icon: Icons.auto_awesome,
              ),
            ],
          ),
        ),
      );
    },
  ).whenComplete(controller.dispose);
}

Future<void> _showLineItemEditor(
  BuildContext context,
  WidgetRef ref, [
  QuoteLineItem? item,
]) async {
  final formKey = GlobalKey<FormBuilderState>();
  final controller = ref.read(appFlowControllerProvider);
  final existing = item;
  final saved = await showModalBottomSheet<QuoteLineItem>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 18,
          ),
          child: FormBuilder(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  existing == null ? 'Add line item' : 'Edit line item',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'title',
                  initialValue: existing?.title ?? '',
                  decoration: const InputDecoration(labelText: 'TITLE'),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 12),
                FormBuilderTextField(
                  name: 'quantityLabel',
                  initialValue: existing?.quantityLabel ?? '1 job',
                  decoration: const InputDecoration(labelText: 'QUANTITY'),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 12),
                FormBuilderTextField(
                  name: 'unitAmount',
                  initialValue: existing?.unitAmount.toString() ?? '',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'UNIT AMOUNT'),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.integer(),
                    FormBuilderValidators.min(1),
                  ]),
                ),
                const SizedBox(height: 12),
                FormBuilderTextField(
                  name: 'totalAmount',
                  initialValue: existing?.totalAmount.toString() ?? '',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'TOTAL AMOUNT'),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.integer(),
                    FormBuilderValidators.min(1),
                  ]),
                ),
                const SizedBox(height: 18),
                _AppButton(
                  label: existing == null ? 'ADD LINE' : 'SAVE LINE',
                  onPressed: () {
                    if (!(formKey.currentState?.saveAndValidate() ?? false)) {
                      return;
                    }
                    final values = formKey.currentState!.value;
                    Navigator.of(sheetContext).pop(
                      QuoteLineItem(
                        id:
                            existing?.id ??
                            'item-${DateTime.now().microsecondsSinceEpoch}',
                        title: (values['title'] as String).trim(),
                        quantityLabel: (values['quantityLabel'] as String)
                            .trim(),
                        unitAmount: _parseAmount(values['unitAmount']),
                        totalAmount: _parseAmount(values['totalAmount']),
                      ),
                    );
                  },
                ),
                if (existing != null) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () async {
                      await controller.removeDraftLineItem(existing.id);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: const Text('REMOVE LINE'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  if (saved == null) return;
  if (existing == null) {
    await controller.addDraftLineItem(saved);
  } else {
    await controller.updateDraftLineItem(saved);
  }
}

int _parseAmount(Object? value) {
  return int.parse(value.toString().replaceAll(RegExp(r'[^0-9]'), ''));
}

class SendQuoteScreen extends ConsumerWidget {
  const SendQuoteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appFlowControllerProvider);

    return _FlowScaffold(
      title: 'SEND QUOTE',
      body: _SendQuotePanel(
        draft: controller.draft,
        recentEmails: controller.recentCustomerEmails,
        onClose: () => context.pop(),
        onSendWhatsApp: () async {
          await controller.markQuoteSent(
            channel: 'whatsapp',
            destination: controller.draft.customerPhone,
          );
          if (!context.mounted) return;
          context.go('/quotes/sent');
        },
        onSendSms: () async {
          await controller.markQuoteSent(
            channel: 'sms',
            destination: controller.draft.customerPhone,
          );
          if (!context.mounted) return;
          context.go('/quotes/sent');
        },
        onMarkSent: () async {
          await controller.markQuoteSent(channel: 'link');
          if (!context.mounted) return;
          context.go('/quotes/sent');
        },
        onSendEmail: (email) async {
          await controller.markQuoteSent(channel: 'email', destination: email);
          if (!context.mounted) return;
          context.go('/quotes/sent');
        },
      ),
    );
  }
}

class QuoteSentScreen extends ConsumerWidget {
  const QuoteSentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appFlowControllerProvider);
    final draft = controller.draft;
    final quoteRef = draft.publicSlug.isEmpty ? draft.id : draft.publicSlug;
    final quoteUrl = _quotePublicUrl(quoteRef);

    return _FlowScaffold(
      title: 'QUOTE SENT',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StatusPill(label: 'Sent'),
          const SizedBox(height: 14),
          Text('Quote sent.', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 12),
          Text(
            'Your customer can open this quote link. Create an account to manage this order, track activity, and create more quotes.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.link),
              title: Text(quoteUrl),
              subtitle: Text('Status: ${draft.status.toUpperCase()}'),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            draft.jobTitle.isEmpty ? 'Full bathroom re-piping' : draft.jobTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Total ${_naira(draft.totalAmount)}'),
        ],
      ),
      footer: _AppButton(
        onPressed: () {
          if (controller.hasAccount) {
            context.go('/home');
            return;
          }

          context.go('/account/phone');
        },
        label: controller.hasAccount
            ? 'Back to dashboard'
            : 'Create account to manage',
      ),
    );
  }
}

void _showSendQuoteSheet(BuildContext context, WidgetRef ref) {
  final parentContext = context;
  final controller = ref.read(appFlowControllerProvider);

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.46,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return _SendQuotePanel(
            draft: controller.draft,
            recentEmails: controller.recentCustomerEmails,
            scrollController: scrollController,
            onClose: () => Navigator.of(sheetContext).pop(),
            onSendWhatsApp: () async {
              Navigator.of(sheetContext).pop();
              await controller.markQuoteSent(
                channel: 'whatsapp',
                destination: controller.draft.customerPhone,
              );
              if (!parentContext.mounted) return;
              parentContext.go('/quotes/sent');
            },
            onSendSms: () async {
              Navigator.of(sheetContext).pop();
              await controller.markQuoteSent(
                channel: 'sms',
                destination: controller.draft.customerPhone,
              );
              if (!parentContext.mounted) return;
              parentContext.go('/quotes/sent');
            },
            onMarkSent: () async {
              Navigator.of(sheetContext).pop();
              await controller.markQuoteSent(channel: 'whatsapp');
              if (!parentContext.mounted) return;
              parentContext.go('/quotes/sent');
            },
            onSendEmail: (email) async {
              Navigator.of(sheetContext).pop();
              await controller.markQuoteSent(
                channel: 'email',
                destination: email,
              );
              if (!parentContext.mounted) return;
              parentContext.go('/quotes/sent');
            },
          );
        },
      );
    },
  );
}

Future<String?> _showCustomerEmailDialog(
  BuildContext context,
  List<String> recentEmails,
) {
  final formKey = GlobalKey<FormBuilderState>();

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: _panel(dialogContext),
        title: const Text('Client email'),
        content: FormBuilder(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormBuilderTextField(
                name: 'email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'EMAIL ADDRESS',
                  hintText: 'client@example.com',
                ),
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(),
                  FormBuilderValidators.email(),
                ]),
              ),
              if (recentEmails.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('RECENT EMAILS', style: _mono(dialogContext, size: 9)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final email in recentEmails)
                      ActionChip(
                        label: Text(email),
                        onPressed: () => Navigator.of(dialogContext).pop(email),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (!(formKey.currentState?.saveAndValidate() ?? false)) {
                return;
              }
              final email = (formKey.currentState!.value['email'] as String)
                  .trim();
              Navigator.of(dialogContext).pop(email);
            },
            child: const Text('Send'),
          ),
        ],
      );
    },
  );
}

String _quoteShareMessage(QuoteDraft draft, String quoteUrl) {
  final title = draft.jobTitle.trim().isEmpty ? 'your quote' : draft.jobTitle;
  return 'Hi ${draft.customerName.trim().isEmpty ? '' : draft.customerName.trim()}, here is $title from QuotePro: $quoteUrl'
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _whatsAppPhone(String phone) {
  return phone.replaceAll(RegExp(r'[^0-9]'), '');
}

Future<bool> _launchExternalQuoteUri(
  BuildContext context, {
  required Uri uri,
  required String failureMessage,
}) async {
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failureMessage)));
  }
  return launched;
}

Future<bool> _launchWhatsAppQuote(
  BuildContext context, {
  required String phone,
  required String message,
}) async {
  final whatsappPhone = _whatsAppPhone(phone);
  if (whatsappPhone.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add a customer phone number first.')),
    );
    return false;
  }

  final appUri = Uri(
    scheme: 'whatsapp',
    host: 'send',
    queryParameters: {'phone': whatsappPhone, 'text': message},
  );
  if (await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
    return true;
  }

  if (!context.mounted) {
    return false;
  }
  final webUri = Uri.https('wa.me', '/$whatsappPhone', {'text': message});
  return _launchExternalQuoteUri(
    context,
    uri: webUri,
    failureMessage: 'Could not open WhatsApp on this device.',
  );
}

Future<bool> _launchSmsQuote(
  BuildContext context, {
  required String phone,
  required String message,
}) async {
  if (phone.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add a customer phone number first.')),
    );
    return false;
  }

  final uri = Uri(
    scheme: 'sms',
    path: phone.trim(),
    queryParameters: {'body': message},
  );
  return _launchExternalQuoteUri(
    context,
    uri: uri,
    failureMessage: 'Could not open SMS on this device.',
  );
}

class _SendQuotePanel extends StatelessWidget {
  const _SendQuotePanel({
    required this.draft,
    required this.recentEmails,
    required this.onClose,
    required this.onSendWhatsApp,
    required this.onSendSms,
    required this.onMarkSent,
    required this.onSendEmail,
    this.scrollController,
  });

  final QuoteDraft draft;
  final List<String> recentEmails;
  final VoidCallback onClose;
  final Future<void> Function() onSendWhatsApp;
  final Future<void> Function() onSendSms;
  final VoidCallback onMarkSent;
  final Future<void> Function(String email) onSendEmail;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final isSheet = scrollController != null;
    final background = _screenBg(context);
    final surface = _panel(context);
    final line = _stroke(context);
    final firstName = draft.customerName.trim().isEmpty
        ? 'your customer'
        : draft.customerName.trim().split(' ').first;
    final phone = draft.customerPhone.trim();
    final quoteRef = draft.publicSlug.isEmpty ? draft.id : draft.publicSlug;
    final quoteUrl = _quotePublicUrl(quoteRef);
    final shareMessage = _quoteShareMessage(draft, quoteUrl);

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: isSheet
            ? const BorderRadius.vertical(top: Radius.circular(24))
            : BorderRadius.zero,
        border: isSheet ? Border(top: BorderSide(color: line)) : null,
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(24, isSheet ? 14 : 0, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isSheet) ...[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _muted(context).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            const _TopProgress(current: 2, total: 3),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '-- SEND QUOTE',
                        style: _mono(context, color: _accent(context)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'To $firstName.',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ],
                  ),
                ),
                _AppIconButton(icon: Icons.close, onPressed: onClose, size: 44),
              ],
            ),
            const SizedBox(height: 18),
            _RecommendedSendTile(
              phone: phone.isEmpty ? 'No phone number added' : phone,
              onTap: phone.isEmpty
                  ? null
                  : () async {
                      final launched = await _launchWhatsAppQuote(
                        context,
                        phone: phone,
                        message: shareMessage,
                      );
                      if (!launched) return;
                      await onSendWhatsApp();
                    },
            ),
            const SizedBox(height: 26),
            Text('OR', style: _mono(context, color: _muted(context))),
            const SizedBox(height: 10),
            _SendOptionRow(
              title: 'COPY LINK',
              subtitle: quoteUrl,
              surface: surface,
              line: line,
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: quoteUrl));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quote link copied')),
                );
              },
            ),
            _SendOptionRow(
              title: 'SEND SMS',
              subtitle: phone.isEmpty
                  ? 'No phone number added'
                  : 'Uses your airtime',
              surface: surface,
              line: line,
              onTap: phone.isEmpty
                  ? null
                  : () async {
                      final launched = await _launchSmsQuote(
                        context,
                        phone: phone,
                        message: shareMessage,
                      );
                      if (!launched) return;
                      await onSendSms();
                    },
            ),
            _SendOptionRow(
              title: 'SEND EMAIL',
              subtitle: 'Enter client email',
              surface: surface,
              line: line,
              onTap: () async {
                final email = await _showCustomerEmailDialog(
                  context,
                  recentEmails,
                );
                if (email == null) return;
                await onSendEmail(email);
              },
            ),
            const SizedBox(height: 28),
            Center(
              child: Text(
                draft.collectDeposit
                    ? 'DEPOSIT ${_naira(draft.depositAmount)} COLLECTED ON ACCEPT'
                    : 'NO ONLINE DEPOSIT ATTACHED',
                style: _mono(context, color: _muted(context), size: 10),
                textAlign: TextAlign.center,
              ),
            ),
            if (!isSheet) ...[
              const SizedBox(height: 22),
              _AppButton(
                onPressed: onMarkSent,
                label: 'MARK SENT',
                icon: Icons.arrow_forward,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecommendedSendTile extends StatelessWidget {
  const _RecommendedSendTile({required this.phone, required this.onTap});

  final String phone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final foreground = enabled
        ? QuoteProColors.clientInk
        : QuoteProColors.clientInk.withValues(alpha: 0.55);

    return Material(
      color: enabled
          ? QuoteProColors.whatsapp
          : QuoteProColors.whatsapp.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                color: foreground,
                child: Icon(
                  Icons.chat_bubble,
                  color: enabled
                      ? QuoteProColors.whatsapp
                      : QuoteProColors.whatsapp.withValues(alpha: 0.8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECOMMENDED',
                      style: _mono(context, color: foreground, size: 10),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SEND VIA WHATSAPP',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontSize: 18 * _typeScale(context),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      phone,
                      style: _mono(context, color: foreground, size: 10),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class _SendOptionRow extends StatelessWidget {
  const _SendOptionRow({
    required this.title,
    required this.subtitle,
    required this.surface,
    required this.line,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Color surface;
  final Color line;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface.withValues(alpha: _isDark(context) ? 0 : 0.35),
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16 * _typeScale(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: _mono(
                          context,
                          color: _muted(context),
                          size: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: _muted(
                    context,
                  ).withValues(alpha: onTap == null ? 0.45 : 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
