part of '../flow_screens.dart';

class BusinessBasicsScreen extends ConsumerStatefulWidget {
  const BusinessBasicsScreen({super.key});

  @override
  ConsumerState<BusinessBasicsScreen> createState() =>
      _BusinessBasicsScreenState();
}

class _BusinessBasicsScreenState extends ConsumerState<BusinessBasicsScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  late bool _enterLineOfWorkManually;

  @override
  void initState() {
    super.initState();
    final savedLineOfWork =
        ref.read(appFlowControllerProvider).activeCompany?.serviceLine ??
        ref.read(appFlowControllerProvider).profile.serviceLine;
    _enterLineOfWorkManually =
        savedLineOfWork.isNotEmpty &&
        !_popularLinesOfWork.contains(savedLineOfWork);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final activeCompany = controller.activeCompany;
    final savedLineOfWork =
        activeCompany?.serviceLine ?? controller.profile.serviceLine;
    final selectedLineOfWork = _enterLineOfWorkManually
        ? _manualLineOfWorkOption
        : _popularLinesOfWork.contains(savedLineOfWork)
        ? savedLineOfWork
        : null;
    final manualLineOfWork = _popularLinesOfWork.contains(savedLineOfWork)
        ? ''
        : savedLineOfWork;

    return _FlowScaffold(
      title: '',
      progressIndex: 1,
      onBack: () {
        unawaited(ref.read(appFlowControllerProvider).signOut());
        context.go('/welcome');
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tell clients\nwho you are.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'This shows up at the top of every quote.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'businessName',
                  initialValue:
                      activeCompany?.businessName ??
                      controller.profile.businessName,
                  decoration: const InputDecoration(labelText: 'BUSINESS NAME'),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 14),
                FormBuilderDropdown<String>(
                  name: 'lineOfWorkPreset',
                  initialValue: selectedLineOfWork,
                  decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                  items: [
                    for (final lineOfWork in _popularLinesOfWork)
                      DropdownMenuItem(
                        value: lineOfWork,
                        child: Text(lineOfWork),
                      ),
                    const DropdownMenuItem(
                      value: _manualLineOfWorkOption,
                      child: Text(_manualLineOfWorkOption),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _enterLineOfWorkManually =
                          value == _manualLineOfWorkOption;
                    });
                  },
                  validator: FormBuilderValidators.required(),
                ),
                if (_enterLineOfWorkManually) ...[
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'serviceLineManual',
                    initialValue: manualLineOfWork,
                    decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                    validator: FormBuilderValidators.required(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      footer: _AppButton(
        onPressed: () async {
          if (_formKey.currentState?.saveAndValidate() ?? false) {
            final values = _formKey.currentState!.value;
            final selectedLineOfWork = values['lineOfWorkPreset'] as String;
            final serviceLine = selectedLineOfWork == _manualLineOfWorkOption
                ? values['serviceLineManual'] as String
                : selectedLineOfWork;

            await controller.saveBusinessBasics(
              businessName: values['businessName'] as String,
              serviceLine: serviceLine,
            );
            if (!context.mounted) return;
            context.push('/quotes/new');
          }
        },
        label: 'CONTINUE',
        icon: Icons.arrow_forward,
      ),
    );
  }
}

const _manualLineOfWorkOption = 'Enter manually';
const _popularLinesOfWork = [
  'Plumbing',
  'Electrical',
  'AC / HVAC',
  'Cleaning',
  'Catering',
  'Events',
  'Photography',
  'Beauty / makeup',
  'Fashion / tailoring',
  'Carpentry',
  'Software / IT services',
];

class AddCompanyScreen extends ConsumerStatefulWidget {
  const AddCompanyScreen({required this.returnTo, super.key});

  final String returnTo;

  @override
  ConsumerState<AddCompanyScreen> createState() => _AddCompanyScreenState();
}

class _AddCompanyScreenState extends ConsumerState<AddCompanyScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _enterLineOfWorkManually = false;

  @override
  Widget build(BuildContext context) {
    return _FlowScaffold(
      title: 'COMPANY',
      onBack: () => context.go(widget.returnTo),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add another\ncompany.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Quotes created under this company will use these details on the invoice.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'businessName',
                  decoration: const InputDecoration(labelText: 'BUSINESS NAME'),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 14),
                FormBuilderDropdown<String>(
                  name: 'lineOfWorkPreset',
                  decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                  items: [
                    for (final lineOfWork in _popularLinesOfWork)
                      DropdownMenuItem(
                        value: lineOfWork,
                        child: Text(lineOfWork),
                      ),
                    const DropdownMenuItem(
                      value: _manualLineOfWorkOption,
                      child: Text(_manualLineOfWorkOption),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _enterLineOfWorkManually =
                          value == _manualLineOfWorkOption;
                    });
                  },
                  validator: FormBuilderValidators.required(),
                ),
                if (_enterLineOfWorkManually) ...[
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'serviceLineManual',
                    decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                    validator: FormBuilderValidators.required(),
                  ),
                ],
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'customerPhone',
                  decoration: const InputDecoration(labelText: 'COMPANY PHONE'),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
        ],
      ),
      footer: _AppButton(
        onPressed: () async {
          if (!(_formKey.currentState?.saveAndValidate() ?? false)) return;
          final values = _formKey.currentState!.value;
          final selectedLineOfWork = values['lineOfWorkPreset'] as String;
          final serviceLine = selectedLineOfWork == _manualLineOfWorkOption
              ? values['serviceLineManual'] as String
              : selectedLineOfWork;
          await ref
              .read(appFlowControllerProvider)
              .addCompany(
                businessName: values['businessName'] as String,
                serviceLine: serviceLine,
                customerPhone: (values['customerPhone'] as String?) ?? '',
              );
          if (!context.mounted) return;
          context.go(widget.returnTo);
        },
        label: 'SAVE COMPANY',
        icon: Icons.arrow_forward,
      ),
    );
  }
}

class EditCompanyScreen extends ConsumerStatefulWidget {
  const EditCompanyScreen({
    required this.companyId,
    required this.returnTo,
    super.key,
  });

  final String companyId;
  final String returnTo;

  @override
  ConsumerState<EditCompanyScreen> createState() => _EditCompanyScreenState();
}

class _EditCompanyScreenState extends ConsumerState<EditCompanyScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _enterLineOfWorkManually = false;
  bool _isSubmitting = false;
  String? _pickedLogoPath;
  String? _error;

  @override
  void initState() {
    super.initState();
    final company = _companyFromController();
    final serviceLine = company?.serviceLine ?? '';
    _enterLineOfWorkManually =
        serviceLine.isNotEmpty && !_popularLinesOfWork.contains(serviceLine);
  }

  CompanyProfile? _companyFromController() {
    final companies = ref.read(appFlowControllerProvider).companies;
    for (final company in companies) {
      if (company.id == widget.companyId) {
        return company;
      }
    }

    return null;
  }

  Future<void> _pickLogo() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (image == null) return;
    setState(() => _pickedLogoPath = image.path);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    CompanyProfile? company;
    for (final item in controller.companies) {
      if (item.id == widget.companyId) {
        company = item;
        break;
      }
    }

    if (company == null) {
      return _FlowScaffold(
        title: 'COMPANY',
        onBack: () => context.go(widget.returnTo),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company\nnot found.',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'This company may have been removed or is no longer available.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    final selectedLineOfWork = _enterLineOfWorkManually
        ? _manualLineOfWorkOption
        : _popularLinesOfWork.contains(company.serviceLine)
        ? company.serviceLine
        : null;
    final manualLineOfWork = _popularLinesOfWork.contains(company.serviceLine)
        ? ''
        : company.serviceLine;

    return _FlowScaffold(
      title: 'COMPANY',
      onBack: () => context.go(widget.returnTo),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit company\nprofile.',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'Update the details and logo used for quote branding.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                _CompanyLogoPreview(
                  company: company,
                  pickedLogoPath: _pickedLogoPath,
                  size: 92,
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _isSubmitting ? null : _pickLogo,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('CHOOSE LOGO'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'businessName',
                  initialValue: company.businessName,
                  decoration: const InputDecoration(labelText: 'BUSINESS NAME'),
                  validator: FormBuilderValidators.required(),
                ),
                const SizedBox(height: 14),
                FormBuilderDropdown<String>(
                  name: 'lineOfWorkPreset',
                  initialValue: selectedLineOfWork,
                  decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                  items: [
                    for (final lineOfWork in _popularLinesOfWork)
                      DropdownMenuItem(
                        value: lineOfWork,
                        child: Text(lineOfWork),
                      ),
                    const DropdownMenuItem(
                      value: _manualLineOfWorkOption,
                      child: Text(_manualLineOfWorkOption),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _enterLineOfWorkManually =
                          value == _manualLineOfWorkOption;
                    });
                  },
                  validator: FormBuilderValidators.required(),
                ),
                if (_enterLineOfWorkManually) ...[
                  const SizedBox(height: 14),
                  FormBuilderTextField(
                    name: 'serviceLineManual',
                    initialValue: manualLineOfWork,
                    decoration: const InputDecoration(labelText: 'WHAT YOU DO'),
                    validator: FormBuilderValidators.required(),
                  ),
                ],
                const SizedBox(height: 14),
                FormBuilderTextField(
                  name: 'customerPhone',
                  initialValue: company.customerPhone,
                  decoration: const InputDecoration(labelText: 'COMPANY PHONE'),
                  keyboardType: TextInputType.phone,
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
                final selectedLineOfWork = values['lineOfWorkPreset'] as String;
                final serviceLine =
                    selectedLineOfWork == _manualLineOfWorkOption
                    ? values['serviceLineManual'] as String
                    : selectedLineOfWork;

                setState(() {
                  _isSubmitting = true;
                  _error = null;
                });

                try {
                  final controller = ref.read(appFlowControllerProvider);
                  await controller.updateCompany(
                    companyId: company!.id,
                    businessName: values['businessName'] as String,
                    serviceLine: serviceLine,
                    customerPhone: (values['customerPhone'] as String?) ?? '',
                    logoUrl: company.logoUrl,
                  );
                  if (_pickedLogoPath != null) {
                    await controller.uploadCompanyLogo(
                      companyId: company.id,
                      filePath: _pickedLogoPath!,
                    );
                  }
                  if (!context.mounted) return;
                  context.go(widget.returnTo);
                } on QuoteProApiException {
                  setState(() {
                    _error =
                        'Unable to save this company. Check upload settings and try again.';
                  });
                } catch (_) {
                  setState(() {
                    _error = 'Unable to save this company right now.';
                  });
                } finally {
                  if (mounted) {
                    setState(() => _isSubmitting = false);
                  }
                }
              },
        label: _isSubmitting ? 'SAVING...' : 'SAVE COMPANY',
        icon: Icons.arrow_forward,
      ),
    );
  }
}

class _CompanyLogoPreview extends StatelessWidget {
  const _CompanyLogoPreview({
    required this.company,
    required this.pickedLogoPath,
    required this.size,
  });

  final CompanyProfile company;
  final String? pickedLogoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = company.businessName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    final logoUrl = company.logoUrl;

    Widget child;
    if (pickedLogoPath != null) {
      child = Image.file(File(pickedLogoPath!), fit: BoxFit.cover);
    } else if (logoUrl != null && logoUrl.isNotEmpty) {
      child = Image.network(
        logoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(child: Text(label)),
      );
    } else {
      child = Center(
        child: Text(
          label.isEmpty ? 'CO' : label,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: size,
        height: size,
        color: _panelHigh(context),
        child: child,
      ),
    );
  }
}
