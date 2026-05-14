part of '../flow_screens.dart';

enum _AppButtonTone { primary, light }

class _TopProgress extends StatelessWidget {
  const _TopProgress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = [
      _accent(context),
      QuoteProColors.hotPink,
      QuoteProColors.amber,
    ];

    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: i <= current
                    ? colors[i % colors.length]
                    : _stroke(context),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (i < total - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _AppChromeHeader extends StatelessWidget {
  const _AppChromeHeader({this.step});

  final String? step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const QuoteProLogoMark(size: 26),
        const SizedBox(width: 8),
        Text(
          'QuotePro',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 16 * _typeScale(context),
            letterSpacing: -0.5,
            height: 1,
          ),
        ),
        const Spacer(),
        Text(step ?? '', style: _mono(context, size: 10.5)),
      ],
    );
  }
}

class _WelcomeStats extends StatelessWidget {
  const _WelcomeStats();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _StatBlock(value: '₦2.4B', label: 'PAID OUT'),
        ),
        SizedBox(width: 14),
        Expanded(
          child: _StatBlock(value: '18,000+', label: 'HUSTLERS'),
        ),
        SizedBox(width: 14),
        Expanded(
          child: _StatBlock(value: '2.3 DAYS', label: 'AVG. TO PAID'),
        ),
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: _stroke(context))),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 18 * _typeScale(context),
              ),
            ),
            const SizedBox(height: 3),
            Text(label, style: _mono(context, size: 9.5)),
          ],
        ),
      ),
    );
  }
}

class _AppButton extends StatelessWidget {
  const _AppButton({
    required this.label,
    required this.onPressed,
    this.tone = _AppButtonTone.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final _AppButtonTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isPrimary = tone == _AppButtonTone.primary;
    final enabled = onPressed != null;
    final background = isPrimary ? _accent(context) : _panelHigh(context);
    final foreground = isPrimary ? _onAccent(context) : _text(context);
    final borderColor = isPrimary ? _accent(context) : _stroke(context);

    return Opacity(
      opacity: enabled ? 1 : 0.56,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            height: 56,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: foreground, size: 16),
                  const SizedBox(width: 10),
                ],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontSize: 14.5 * _typeScale(context),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppIconButton extends StatelessWidget {
  const _AppIconButton({
    required this.icon,
    required this.onPressed,
    this.tone = _AppButtonTone.light,
    this.size = 40,
    this.showBadge = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final _AppButtonTone tone;
  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final isPrimary = tone == _AppButtonTone.primary;
    const radius = 12.0;
    final background = isPrimary ? _accent(context) : _panelHigh(context);
    final foreground = isPrimary ? _onAccent(context) : _text(context);
    final borderColor = isPrimary ? _accent(context) : _stroke(context);
    final showGlow = isPrimary && !_isDark(context);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor),
            boxShadow: showGlow
                ? const [
                    BoxShadow(
                      color: Color(0x55D7FF2F),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: foreground, size: size * 0.46),
              if (showBadge)
                Positioned(
                  top: -size * 0.08,
                  right: -size * 0.08,
                  child: Container(
                    width: size * 0.24,
                    height: size * 0.24,
                    decoration: BoxDecoration(
                      color: QuoteProColors.hotPink,
                      shape: BoxShape.circle,
                      border: Border.all(color: background, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlowScaffold extends StatelessWidget {
  const _FlowScaffold({
    required this.title,
    required this.body,
    this.footer,
    this.onBack,
    this.leadingIcon = Icons.arrow_back,
    this.progressIndex,
  });

  final String title;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onBack;
  final IconData leadingIcon;
  final int? progressIndex;

  @override
  Widget build(BuildContext context) {
    final showHeader = onBack != null || title.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: _screenBg(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (progressIndex != null) ...[
                      _TopProgress(current: progressIndex!, total: 3),
                      const SizedBox(height: 18),
                    ],
                    if (showHeader) ...[
                      Row(
                        children: [
                          if (onBack != null)
                            _AppIconButton(
                              icon: leadingIcon,
                              onPressed: onBack,
                              tone: _AppButtonTone.light,
                              size: 34,
                            ),
                          if (title.trim().isNotEmpty)
                            Expanded(
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: _mono(
                                  context,
                                  color: _text(context),
                                  size: 10,
                                ),
                              ),
                            )
                          else
                            const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                    body,
                  ],
                ),
              ),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                decoration: BoxDecoration(
                  color: _screenBg(context).withValues(alpha: 0.94),
                  border: Border(top: BorderSide(color: _stroke(context))),
                ),
                child: SizedBox(width: double.infinity, child: footer),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent(context)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_panelHigh(context), _panel(context)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: _mono(context, color: _accent(context)),
          ),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 10),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panelHigh(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _stroke(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 15 * _typeScale(context),
              color: _accent(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: _muted(context)),
          ),
        ],
      ),
    );
  }
}

class _StarterTile extends StatelessWidget {
  const _StarterTile({required this.title, required this.subtitle, this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _QuotePaperCard extends StatelessWidget {
  const _QuotePaperCard({
    required this.draft,
    this.onEdit,
    this.manualEditing = false,
    this.onEditLine,
    this.onAddLine,
  });

  final QuoteDraft draft;
  final VoidCallback? onEdit;
  final bool manualEditing;
  final ValueChanged<QuoteLineItem>? onEditLine;
  final VoidCallback? onAddLine;

  @override
  Widget build(BuildContext context) {
    final darkMode = _isDark(context);
    final draftSurface = darkMode
        ? QuoteProColors.graphiteRaised
        : QuoteProColors.lightSurface;
    final draftPanel = darkMode
        ? QuoteProColors.graphiteElevated
        : const Color(0xFFF7F7F7);
    final draftLine = darkMode ? QuoteProColors.line : QuoteProColors.lightLine;
    final draftText = darkMode ? QuoteProColors.ink : QuoteProColors.clientInk;
    final draftMuted = darkMode
        ? QuoteProColors.ink60
        : QuoteProColors.lightMuted;

    final customerName = draft.customerName.isEmpty
        ? 'Adunni Okafor'
        : draft.customerName;
    final customerPhone = draft.customerPhone.isEmpty
        ? '+234 807 512 3391'
        : draft.customerPhone;
    final location = draft.customerLocation.isEmpty
        ? 'Lekki 1'
        : draft.customerLocation.toUpperCase();
    final title = draft.jobTitle.isEmpty
        ? 'Bathroom re-piping'
        : draft.jobTitle.replaceFirstMapped(
            RegExp(r'^\w'),
            (match) => match.group(0)!.toUpperCase(),
          );
    final companyName = draft.companyName.isEmpty
        ? 'Your business'
        : draft.companyName;
    final companyServiceLine = draft.companyServiceLine.isEmpty
        ? 'Service provider'
        : draft.companyServiceLine;

    TextStyle draftStyle({double? size, FontWeight? weight, Color? color}) =>
        Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: color ?? draftText,
          fontSize: size == null ? null : size * _typeScale(context),
          fontWeight: weight,
        );

    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: draftSurface,
        border: Border.all(color: draftLine),
        borderRadius: BorderRadius.circular(2),
      ),
      child: DefaultTextStyle(
        style: draftStyle(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '* DRAFTED · TAP TO EDIT',
                  style: _mono(context, color: _accent(context)),
                ),
                const Spacer(),
                Text(
                  'UNDO ↺',
                  style: _mono(context, color: draftMuted, size: 9.5),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _BrandMark(
                  size: 34,
                  logoUrl: draft.companyLogoUrl,
                  label: companyName
                      .split(' ')
                      .where((part) => part.isNotEmpty)
                      .take(2)
                      .map((part) => part[0])
                      .join()
                      .toUpperCase(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        companyName,
                        style: draftStyle(size: 15, weight: FontWeight.w900),
                      ),
                      Text(
                        companyServiceLine,
                        style: _mono(context, color: draftMuted, size: 9),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: draftPanel,
                border: Border.all(color: draftLine),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    color: QuoteProColors.hotPink,
                    child: Text(
                      customerName
                          .split(' ')
                          .where((part) => part.isNotEmpty)
                          .take(2)
                          .map((part) => part[0])
                          .join()
                          .toUpperCase(),
                      style: draftStyle(
                        color: QuoteProColors.clientInk,
                        weight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName,
                          style: draftStyle(size: 17, weight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$customerPhone · $location',
                          style: _mono(context, color: draftMuted, size: 9.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: draftPanel,
                border: Border.all(color: draftLine),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: draftStyle(
                              size: 14.5,
                              weight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          '${draft.items.length} ITEMS',
                          style: _mono(
                            context,
                            color: _accent(context),
                            size: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: draftLine),
                  if (draft.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'No line items yet. Add one to price this quote.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  for (final (index, item) in draft.items.indexed) ...[
                    InkWell(
                      onTap: manualEditing
                          ? () => onEditLine?.call(item)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: draftStyle(
                                      size: 15.5,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.quantityLabel.toUpperCase()} · ${_naira(item.unitAmount)}',
                                    style: _mono(
                                      context,
                                      color: draftMuted,
                                      size: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _naira(item.totalAmount),
                              style: draftStyle(
                                size: 16,
                                weight: FontWeight.w900,
                              ),
                            ),
                            if (manualEditing) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.edit_outlined,
                                color: _accent(context),
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (index < draft.items.length - 1)
                      Divider(height: 1, color: draftLine),
                  ],
                  if (manualEditing)
                    InkWell(
                      onTap: onAddLine,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '+ ADD LINE',
                            style: _mono(
                              context,
                              color: _accent(context),
                              size: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: draftPanel,
                border: Border.all(color: draftLine),
              ),
              child: Column(
                children: [
                  _DraftValueRow(
                    label: 'SUBTOTAL',
                    value: _naira(draft.subtotal),
                    muted: draftMuted,
                    text: draftText,
                  ),
                  const SizedBox(height: 10),
                  _DraftValueRow(
                    label: 'VAT (${(draft.vatRate * 100).toStringAsFixed(1)}%)',
                    value: _naira(draft.vatAmount),
                    muted: draftMuted,
                    text: draftText,
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: draftLine),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        'TOTAL',
                        style: _mono(context, color: _accent(context)),
                      ),
                      const Spacer(),
                      Text(
                        _naira(draft.totalAmount),
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              color: _accent(context),
                              fontSize: 36 * _typeScale(context),
                              height: 0.9,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (onEdit == null) {
      return card;
    }

    return Semantics(
      button: true,
      label: 'Edit quote draft',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onEdit,
        child: card,
      ),
    );
  }
}

class _DraftValueRow extends StatelessWidget {
  const _DraftValueRow({
    required this.label,
    required this.value,
    required this.muted,
    required this.text,
  });

  final String label;
  final String value;
  final Color muted;
  final Color text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: _mono(context, color: muted, size: 10)),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: text,
            fontSize: 16 * _typeScale(context),
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.size = 44, this.label = '[]', this.logoUrl});

  final double size;
  final String label;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final url = logoUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: _accent(context)),
        alignment: Alignment.center,
        child: url == null || url.isEmpty
            ? Text(
                label,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: _onAccent(context),
                  fontSize: size * 0.36,
                  fontWeight: FontWeight.w900,
                ),
              )
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) => Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _onAccent(context),
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _accent(
          context,
        ).withValues(alpha: _isDark(context) ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: _accent(context),
          fontWeight: FontWeight.w700,
          fontSize: 11.5 * _typeScale(context),
        ),
      ),
    );
  }
}
