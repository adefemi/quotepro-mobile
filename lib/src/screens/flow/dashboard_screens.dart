part of '../flow_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardTabShell(initialTab: _NavTab.home);
  }
}

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardTabShell(initialTab: _NavTab.me);
  }
}

Color _quoteStatusColor(String status) {
  switch (status) {
    case 'paid':
      return QuoteProColors.whatsapp;
    case 'partial':
      return QuoteProColors.whatsapp;
    case 'viewed':
      return QuoteProColors.amber;
    case 'accepted':
      return QuoteProColors.purple;
    case 'sent':
      return const Color(0xFF4AA3FF);
    case 'draft':
      return QuoteProColors.lightMuted;
    default:
      return QuoteProColors.primary;
  }
}

String _quoteStatusLabel(String status) {
  switch (status) {
    case 'partial':
      return 'PART PAID';
    case 'paid':
      return 'PAID';
    case 'viewed':
      return 'VIEWED';
    case 'accepted':
      return 'ACCEPTED';
    case 'sent':
      return 'SENT';
    case 'draft':
      return 'DRAFT';
    case 'expired':
      return 'EXPIRED';
    default:
      return status.toUpperCase();
  }
}

_HomeQuote _homeRowFromDraft(QuoteDraft q) {
  return _HomeQuote(
    id: q.id,
    title: q.jobTitle.isEmpty ? 'Quote' : q.jobTitle,
    customer: q.customerName.isEmpty ? '—' : q.customerName,
    time: '',
    amount: q.totalAmount,
    status: _quoteStatusLabel(q.status),
    statusColor: _quoteStatusColor(q.status),
  );
}

class _HomeDashboardContent extends ConsumerStatefulWidget {
  const _HomeDashboardContent();

  @override
  ConsumerState<_HomeDashboardContent> createState() =>
      _HomeDashboardContentState();
}

class _HomeDashboardContentState extends ConsumerState<_HomeDashboardContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(appFlowControllerProvider.notifier).refreshDashboard(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _text(context);
    final muted = _muted(context);
    final accent = _accent(context);
    final controller = ref.watch(appFlowControllerProvider);
    final dash = controller.dashboard;
    final loading = controller.dashboardLoading || controller.homeQuotesLoading;
    final err = controller.dashboardError ?? controller.homeQuotesError;
    final companyLabel = _activeCompanyName(controller);
    final companyLogoUrl = _activeCompanyLogoUrl(controller);
    final initials = _companyInitials(companyLabel);
    final paidTotal = dash?.paidTotal ?? 0;
    final quoteCount = dash?.quoteCount ?? 0;
    final activeCount = dash?.activeCount ?? 0;
    final acceptedCount = dash?.acceptedCount ?? 0;
    final recent = controller.homeQuotes;
    final totalShown = controller.homeQuotesTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BrandMark(size: 40, label: initials, logoUrl: companyLogoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat(
                      'EEE · d MMM',
                    ).format(DateTime.now()).toUpperCase(),
                    style: _mono(context, size: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    companyLabel,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 16 * _typeScale(context),
                    ),
                  ),
                ],
              ),
            ),
            _AppIconButton(
              icon: Icons.notifications_none,
              onPressed: () => context.go('/notifications'),
              size: 46,
              showBadge: controller.hasUnreadNotifications,
            ),
          ],
        ),
        const SizedBox(height: 28),
        if (loading) ...[
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 12),
        ],
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(err, style: TextStyle(color: QuoteProColors.hotPink)),
          ),
        Text(
          'COLLECTED (PARTIAL + PAID)',
          style: _mono(context, color: muted, size: 10.5),
        ),
        const SizedBox(height: 6),
        Text(
          _naira(paidTotal),
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 8),
        Text(
          '$quoteCount quotes · $activeCount active pipeline · $acceptedCount accepted/partial/paid',
          style: _mono(
            context,
            color: accent,
            size: 11.5,
          )?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.25),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: _HomeStatSegment(label: '$quoteCount TOTAL', color: null),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 3,
              child: _HomeStatSegment(
                label: '$activeCount ACTIVE',
                color: QuoteProColors.amber,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 3,
              child: _HomeStatSegment(
                label: '$acceptedCount WON',
                color: QuoteProColors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            _HomeFilter(
              label: 'ALL',
              active: controller.homeQuoteFilter == 'all',
              onTap: () => unawaited(controller.setHomeQuoteFilter('all')),
            ),
            _HomeFilter(
              label: 'UNPAID',
              active: controller.homeQuoteFilter == 'unpaid',
              onTap: () => unawaited(controller.setHomeQuoteFilter('unpaid')),
            ),
            _HomeFilter(
              label: 'VIEWED',
              active: controller.homeQuoteFilter == 'viewed',
              onTap: () => unawaited(controller.setHomeQuoteFilter('viewed')),
            ),
            _HomeFilter(
              label: 'DRAFTS',
              active: controller.homeQuoteFilter == 'drafts',
              onTap: () => unawaited(controller.setHomeQuoteFilter('drafts')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: _stroke(context))),
          ),
          child: Column(
            children: [
              if (recent.isEmpty && !loading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    _emptyQuoteFilterMessage(controller.homeQuoteFilter),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              for (var i = 0; i < recent.length; i++)
                InkWell(
                  onTap: () => context.push(
                    '/quotes/tracking?id=${Uri.encodeComponent(recent[i].id)}',
                  ),
                  child: _HomeQuoteTile(
                    quote: _homeRowFromDraft(recent[i]),
                    showDivider: i < recent.length - 1,
                    onArchive: () => _archiveQuote(context, recent[i]),
                    onDelete: () => _confirmDeleteQuote(context, recent[i]),
                  ),
                ),
              if (controller.homeQuotesLoadingMore)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 18,
              height: 2,
              color: muted.withValues(alpha: 0.35),
            ),
            const SizedBox(width: 8),
            Text(
              'RECENT QUOTES',
              style: _mono(context, color: muted, size: 10.5),
            ),
            const Spacer(),
            Text(
              totalShown == 0
                  ? '0 SHOWN'
                  : '${recent.length} OF $totalShown SHOWN',
              style: _mono(
                context,
                color: text.withValues(alpha: 0.72),
                size: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _archiveQuote(BuildContext context, QuoteDraft quote) async {
    try {
      await ref.read(appFlowControllerProvider).archiveQuote(quote.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Quote archived.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not archive quote.')));
    }
  }

  Future<void> _confirmDeleteQuote(
    BuildContext context,
    QuoteDraft quote,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete quote?'),
          content: Text(
            'This will permanently delete ${quote.jobTitle.isEmpty ? 'this quote' : quote.jobTitle}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await ref.read(appFlowControllerProvider).deleteQuote(quote.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Quote deleted.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not delete quote.')));
    }
  }
}

class _HomeStatSegment extends StatelessWidget {
  const _HomeStatSegment({required this.label, required this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final background = color ?? _panelHigh(context);
    final foreground = color == null
        ? _text(context)
        : QuoteProColors.clientInk;

    return Container(
      height: 36,
      alignment: Alignment.center,
      color: background,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _mono(
          context,
          color: foreground,
          size: 10,
        )?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.1),
      ),
    );
  }
}

class _HomeFilter extends StatelessWidget {
  const _HomeFilter({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: _mono(
                context,
                color: active ? _accent(context) : _muted(context),
                size: 10.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 24,
              height: 2,
              color: active ? _accent(context) : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

String _emptyQuoteFilterMessage(String filter) {
  return switch (filter) {
    'unpaid' => 'No unpaid quotes yet.',
    'viewed' => 'No viewed quotes yet.',
    'drafts' => 'No draft quotes yet.',
    _ => 'No quotes yet — tap NEW to create one.',
  };
}

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardTabShell(initialTab: _NavTab.templates);
  }
}

List<_QuoteTemplate> _templatesFromQuotes(List<QuoteDraft> quotes) {
  final byTitle = <String, List<QuoteDraft>>{};
  for (final q in quotes) {
    final t = q.jobTitle.trim().isEmpty ? 'General quote' : q.jobTitle.trim();
    byTitle.putIfAbsent(t, () => []).add(q);
  }
  const backgrounds = [
    Color(0xFFE6EEF4),
    Color(0xFFEAF1E8),
    Color(0xFFF5E3DA),
    Color(0xFFF6EAD3),
    Color(0xFFEDE5DA),
  ];
  const icons = ['🚿', '💧', '🔥', '📋', '🍽️'];
  var i = 0;
  return [
    for (final e in byTitle.entries)
      _QuoteTemplate(
        category: e.value.first.companyServiceLine.isEmpty
            ? 'Saved'
            : e.value.first.companyServiceLine,
        title: e.key,
        items: e.value.first.items.length,
        uses: e.value.length,
        icon: icons[i % icons.length],
        background: backgrounds[i++ % backgrounds.length],
        source: e.value.first,
      ),
  ];
}

class _TemplatesContent extends ConsumerStatefulWidget {
  const _TemplatesContent();

  @override
  ConsumerState<_TemplatesContent> createState() => _TemplatesContentState();
}

class _TemplatesContentState extends ConsumerState<_TemplatesContent> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(appFlowControllerProvider).templateSearch,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(appFlowControllerProvider.notifier).refreshTemplates(),
      );
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final templates = _templatesFromQuotes(controller.templateQuotes);
    final loading = controller.templatesLoading;
    final err = controller.templatesError;
    final activeServiceLine = controller.templateServiceLine;
    final categories = controller.templateCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jobs you’ve\ndone before.',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (value) {
            _searchDebounce?.cancel();
            _searchDebounce = Timer(const Duration(milliseconds: 350), () {
              unawaited(
                ref
                    .read(appFlowControllerProvider.notifier)
                    .setTemplateSearch(value),
              );
            });
          },
          decoration: InputDecoration(
            hintText: 'Search templates',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Center(
              widthFactor: 1,
              child: _AppIconButton(
                icon: Icons.add,
                onPressed: () =>
                    context.push('/quotes/new?returnTo=/templates'),
                tone: _AppButtonTone.primary,
                size: 36,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _CategoryPill(
                label: 'All',
                active: activeServiceLine == null,
                onTap: () => unawaited(controller.setTemplateServiceLine(null)),
              ),
              for (final category in categories)
                _CategoryPill(
                  label: category,
                  active: activeServiceLine == category,
                  onTap: () =>
                      unawaited(controller.setTemplateServiceLine(category)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (loading) const LinearProgressIndicator(minHeight: 2),
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              err,
              style: const TextStyle(color: QuoteProColors.hotPink),
            ),
          ),
        if (!loading && templates.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'Send quotes to build reusable templates from your job titles.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        for (final template in templates)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TemplateTile(template: template),
          ),
        if (controller.templatesLoadingMore)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (controller.templateQuotesTotal > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              '${controller.templateQuotes.length} OF ${controller.templateQuotesTotal} SHOWN',
              style: _mono(context, color: _muted(context), size: 9),
            ),
          ),
      ],
    );
  }
}

IconData _timelineIconForKind(String kind) {
  switch (kind) {
    case 'sent':
      return Icons.send_outlined;
    case 'viewed':
      return Icons.visibility_outlined;
    case 'accepted':
      return Icons.check;
    case 'deposit_paid':
    case 'balance_paid':
      return Icons.payments_outlined;
    case 'payment_failed':
      return Icons.error_outline;
    case 'revision_requested':
      return Icons.rate_review_outlined;
    case 'review_received':
      return Icons.star_border;
    default:
      return Icons.circle_outlined;
  }
}

_TrackingEvent _trackingFromTimeline(QuoteTimelineEvent e) {
  return _TrackingEvent(
    title: e.kind.replaceAll('_', ' ').toUpperCase(),
    subtitle: e.label,
    time: DateFormat('MMM d · HH:mm').format(e.at.toLocal()),
    icon: _timelineIconForKind(e.kind),
    color: QuoteProColors.lightPrimary,
  );
}

class QuoteTrackingScreen extends ConsumerStatefulWidget {
  const QuoteTrackingScreen({super.key, this.quoteRef});

  final String? quoteRef;

  @override
  ConsumerState<QuoteTrackingScreen> createState() =>
      _QuoteTrackingScreenState();
}

class _QuoteTrackingScreenState extends ConsumerState<QuoteTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(appFlowControllerProvider).draft;
      final id = widget.quoteRef ?? draft.id;
      if (id.isEmpty) {
        return;
      }
      unawaited(
        ref.read(appFlowControllerProvider.notifier).loadQuoteDetail(id),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appFlowControllerProvider);
    final draft = ctrl.draft;
    final detail = ctrl.quoteDetail;
    final loading = ctrl.quoteDetailLoading;
    final err = ctrl.quoteDetailError;
    final requestedRef = widget.quoteRef;
    final loadedQuote = detail?.quote;
    final quote = loadedQuote;
    final display =
        quote ??
        (requestedRef == null || requestedRef.isEmpty
            ? draft
            : QuoteDraft.empty().copyWith(id: requestedRef));
    final events = detail?.timeline ?? const <QuoteTimelineEvent>[];
    final text = _text(context);
    final muted = _muted(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        if (context.canPop()) {
          context.pop();
          return;
        }
        context.go(requestedRef == null ? '/home' : '/notifications');
      },
      child: _FlowScaffold(
        title: display.id.isEmpty ? 'Quote' : display.id,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  err,
                  style: const TextStyle(color: QuoteProColors.hotPink),
                ),
              ),
            _StatusPill(
              label: display.status.isEmpty
                  ? '—'
                  : display.status.toUpperCase(),
            ),
            const SizedBox(height: 14),
            Text(
              _naira(display.totalAmount),
              style: Theme.of(context).textTheme.displayLarge,
            ),
            Text(
              'from ${display.customerName.isEmpty ? '—' : display.customerName}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: muted,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${display.jobTitle.isEmpty ? 'Quote' : display.jobTitle} · ${display.publicSlug.isEmpty ? display.id : display.publicSlug}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: text.withValues(alpha: 0.76),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 16 * _typeScale(context),
              ),
            ),
            const SizedBox(height: 12),
            if (!loading && events.isEmpty)
              Text(
                'No activity logged yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            for (var i = 0; i < events.length; i++)
              _TimelineTile(
                event: _trackingFromTimeline(events[i]),
                isLast: i == events.length - 1,
              ),
          ],
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AppButton(
              onPressed: quote == null
                  ? null
                  : () async {
                      await ref
                          .read(appFlowControllerProvider)
                          .openQuoteForPreview(quote);
                      if (!context.mounted) return;
                      context.push('/quotes/preview');
                    },
              label: 'Edit quote',
            ),
            const SizedBox(height: 10),
            _AppButton(
              onPressed: quote == null
                  ? null
                  : () async {
                      await ref
                          .read(appFlowControllerProvider)
                          .openQuoteForPreview(quote);
                      if (!context.mounted) return;
                      _showSendQuoteSheet(context, ref);
                    },
              label: 'Resend quote',
              tone: _AppButtonTone.light,
            ),
            const SizedBox(height: 10),
            _AppButton(
              onPressed: () => context.go('/home'),
              label: 'Back to dashboard',
              tone: _AppButtonTone.light,
            ),
          ],
        ),
      ),
    );
  }
}

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DashboardTabShell(initialTab: _NavTab.earnings);
  }
}

class _EarningsDashboardContent extends ConsumerStatefulWidget {
  const _EarningsDashboardContent();

  @override
  ConsumerState<_EarningsDashboardContent> createState() =>
      _EarningsDashboardContentState();
}

class _EarningsDashboardContentState
    extends ConsumerState<_EarningsDashboardContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(appFlowControllerProvider.notifier).refreshEarnings());
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appFlowControllerProvider);
    final e = ctrl.earnings;
    final loading = ctrl.earningsLoading;
    final err = ctrl.earningsError;
    final paid = e?.paidAmount ?? 0;
    final paidCount = e?.paidCount ?? 0;
    final top = e?.topCustomers ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('EARNINGS', style: _mono(context, color: _text(context))),
            const Spacer(),
            Text('EXPORT ↓', style: _mono(context, color: _accent(context))),
          ],
        ),
        const SizedBox(height: 28),
        if (loading) ...[
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 12),
        ],
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              err,
              style: const TextStyle(color: QuoteProColors.hotPink),
            ),
          ),
        Text(
          'GROSS COLLECTED (PAID)',
          style: _mono(context, color: _muted(context)),
        ),
        const SizedBox(height: 4),
        Text(_naira(paid), style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 4),
        Text(
          '$paidCount completed Paystack payments',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: _accent(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.18,
          children: [
            _MetricCard(
              label: 'Total paid in',
              value: _compactNaira(paid),
              sub: 'All recorded payments',
            ),
            _MetricCard(
              label: 'Payment count',
              value: '$paidCount',
              sub: 'Completed',
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Top customers',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontSize: 16 * _typeScale(context)),
        ),
        const SizedBox(height: 10),
        if (top.isEmpty && !loading)
          Text(
            'Paid quote totals will appear here once customers pay deposits.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < top.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    title: Text(top[i].name),
                    subtitle: const Text('Paid quote volume'),
                    trailing: Text(
                      _compactNaira(top[i].amount),
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(fontSize: 17),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _MeContent extends ConsumerWidget {
  const _MeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appFlowControllerProvider);
    final activeCompany = controller.activeCompany;
    final companyName = _activeCompanyName(controller);
    final payoutAccounts = controller.payoutAccounts;
    final otherCompanies = controller.companies
        .where((company) => company.id != activeCompany?.id)
        .toList();
    final defaultPayout = controller.defaultPayoutAccount;
    final otherPayoutAccounts = payoutAccounts
        .where((account) => account.id != defaultPayout?.id)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _BrandMark(
              size: 44,
              logoUrl: _activeCompanyLogoUrl(controller),
              label: _companyInitials(companyName),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PROVIDER PROFILE', style: _mono(context)),
                  const SizedBox(height: 3),
                  Text(
                    companyName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            _AppIconButton(
              icon: Icons.settings_outlined,
              onPressed: () => context.push('/settings'),
              size: 42,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.business_outlined),
                title: const Text('Companies'),
                subtitle: Text(
                  controller.companies.isEmpty
                      ? 'Add company profiles for quote branding'
                      : '${controller.companies.length} company profile${controller.companies.length == 1 ? '' : 's'}',
                ),
                trailing: TextButton(
                  onPressed: () => context.push('/companies/new?returnTo=/me'),
                  child: const Text('ADD'),
                ),
              ),
              if (activeCompany != null) ...[
                const Divider(height: 1),
                _SelectableCompanyTile(
                  company: activeCompany,
                  selected: true,
                  subtitle: 'Selected quote company · Tap to edit',
                  onTap: () => context.push(
                    '/companies/${activeCompany.id}/edit?returnTo=/me',
                  ),
                  onEdit: () => context.push(
                    '/companies/${activeCompany.id}/edit?returnTo=/me',
                  ),
                ),
              ],
              if (otherCompanies.isNotEmpty) ...[
                const Divider(height: 1),
                ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.expand_more),
                  title: Text('Other companies (${otherCompanies.length})'),
                  subtitle: const Text('Expand to switch company'),
                  children: [
                    for (final company in otherCompanies)
                      _SelectableCompanyTile(
                        company: company,
                        selected: false,
                        subtitle: company.serviceLine,
                        onTap: () => controller.selectCompany(company.id),
                        onEdit: () => context.push(
                          '/companies/${company.id}/edit?returnTo=/me',
                        ),
                      ),
                  ],
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: const Text('Payout accounts'),
                subtitle: Text(
                  payoutAccounts.isEmpty
                      ? 'No payout account connected'
                      : '${payoutAccounts.length} account${payoutAccounts.length == 1 ? '' : 's'} connected',
                ),
                trailing: TextButton(
                  onPressed: () => _showAddPayoutAccountSheet(context, ref),
                  child: const Text('ADD'),
                ),
              ),
              if (defaultPayout != null) ...[
                const Divider(height: 1),
                _SelectablePayoutTile(
                  account: defaultPayout,
                  selected: true,
                  subtitle: 'Default payout',
                  onTap: () {},
                ),
              ],
              if (otherPayoutAccounts.isNotEmpty) ...[
                const Divider(height: 1),
                ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.expand_more),
                  title: Text(
                    'Other payout accounts (${otherPayoutAccounts.length})',
                  ),
                  subtitle: const Text('Expand to change default'),
                  children: [
                    for (final account in otherPayoutAccounts)
                      _SelectablePayoutTile(
                        account: account,
                        selected: false,
                        subtitle: 'Tap to make default',
                        onTap: () =>
                            unawaited(controller.setDefaultPayout(account.id)),
                      ),
                  ],
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: QuoteProColors.hotPink,
                ),
                title: const Text('Log out'),
                subtitle: const Text('Return to the welcome screen'),
                onTap: () {
                  unawaited(ref.read(appFlowControllerProvider).signOut());
                  context.go('/welcome');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectableCompanyTile extends StatelessWidget {
  const _SelectableCompanyTile({
    required this.company,
    required this.selected,
    required this.subtitle,
    required this.onTap,
    this.onEdit,
  });

  final CompanyProfile company;
  final bool selected;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(company.businessName),
      subtitle: Text(subtitle),
      trailing: onEdit == null
          ? null
          : TextButton(onPressed: onEdit, child: const Text('EDIT')),
    );
  }
}

class _SelectablePayoutTile extends StatelessWidget {
  const _SelectablePayoutTile({
    required this.account,
    required this.selected,
    required this.subtitle,
    required this.onTap,
  });

  final PayoutAccount account;
  final bool selected;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text('${account.bankName} ****${account.accountLast4}'),
      subtitle: Text(subtitle),
    );
  }
}

void _showAddPayoutAccountSheet(BuildContext context, WidgetRef _) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => const _AddPayoutAccountSheet(),
  );
}

class _AddPayoutAccountSheet extends ConsumerStatefulWidget {
  const _AddPayoutAccountSheet();

  @override
  ConsumerState<_AddPayoutAccountSheet> createState() =>
      _AddPayoutAccountSheetState();
}

class _AddPayoutAccountSheetState
    extends ConsumerState<_AddPayoutAccountSheet> {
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add payout account',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<PayoutBank>>(
            future: _banksFuture,
            builder: (context, snapshot) {
              return FormBuilder(
                key: _formKey,
                child: _PayoutAccountFields(
                  banks: _banks,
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
          _AppButton(
            label: 'SAVE PAYOUT ACCOUNT',
            icon: Icons.arrow_forward,
            onPressed: _banks.isEmpty ? null : _savePayoutAccount,
          ),
        ],
      ),
    );
  }

  Future<void> _savePayoutAccount() async {
    if (!(_formKey.currentState?.saveAndValidate() ?? false)) {
      return;
    }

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
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

enum _NavTab { home, templates, earnings, me }

class _DashboardTabShell extends ConsumerStatefulWidget {
  const _DashboardTabShell({required this.initialTab});

  final _NavTab initialTab;

  @override
  ConsumerState<_DashboardTabShell> createState() => _DashboardTabShellState();
}

class _DashboardTabShellState extends ConsumerState<_DashboardTabShell> {
  static const _autoLoadExtentThreshold = 700.0;

  late _NavTab _active = widget.initialTab;

  @override
  void didUpdateWidget(covariant _DashboardTabShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _active = widget.initialTab;
    }
  }

  Widget get _body {
    return switch (_active) {
      _NavTab.home => const _HomeDashboardContent(),
      _NavTab.templates => const _TemplatesContent(),
      _NavTab.earnings => const _EarningsDashboardContent(),
      _NavTab.me => const _MeContent(),
    };
  }

  bool get _showBrandHeader => _active == _NavTab.templates;

  void _selectTab(_NavTab tab) {
    if (tab == _active) return;
    setState(() => _active = tab);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical ||
        notification.metrics.extentAfter > _autoLoadExtentThreshold) {
      return false;
    }

    final controller = ref.read(appFlowControllerProvider);
    switch (_active) {
      case _NavTab.home:
        if (controller.homeQuotesHasMore &&
            !controller.homeQuotesLoading &&
            !controller.homeQuotesLoadingMore) {
          unawaited(controller.loadMoreHomeQuotes());
        }
      case _NavTab.templates:
        if (controller.templateQuotesHasMore &&
            !controller.templatesLoading &&
            !controller.templatesLoadingMore) {
          unawaited(controller.loadMoreTemplates());
        }
      case _NavTab.earnings:
      case _NavTab.me:
        break;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);
    final companyName = _activeCompanyName(controller);
    final companyLogoUrl = _activeCompanyLogoUrl(controller);
    final companyInitials = _companyInitials(companyName);

    return Scaffold(
      backgroundColor: _screenBg(context),
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: _handleScrollNotification,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_showBrandHeader) ...[
                  Row(
                    children: [
                      _BrandMark(
                        size: 32,
                        label: companyInitials,
                        logoUrl: companyLogoUrl,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          companyName,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontSize: 15 * _typeScale(context)),
                        ),
                      ),
                      _AppIconButton(
                        icon: Icons.notifications_none,
                        onPressed: () => context.go('/notifications'),
                        size: 36,
                        showBadge: controller.hasUnreadNotifications,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                _body,
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _BottomNav(active: _active, onSelect: _selectTab),
    );
  }
}

class _BottomNav extends ConsumerWidget {
  const _BottomNav({required this.active, required this.onSelect});

  final _NavTab active;
  final ValueChanged<_NavTab> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget item({
      required _NavTab tab,
      required String label,
      required IconData icon,
    }) {
      final selected = active == tab;
      final color = selected ? _accent(context) : _muted(context);

      return Expanded(
        child: InkWell(
          onTap: () => onSelect(tab),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 28 : 0,
                height: 2,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: selected ? _accent(context) : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 5),
              Text(
                label.toUpperCase(),
                style: _mono(context, color: color, size: 9.5)?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget newQuoteAction() {
      return SizedBox(
        width: 78,
        child: Center(
          child: InkWell(
            onTap: () => _showNewQuoteFlowSheet(context, ref, active),
            borderRadius: BorderRadius.circular(1),
            child: Container(
              width: 64,
              height: 54,
              decoration: BoxDecoration(
                color: _accent(context),
                borderRadius: BorderRadius.circular(1),
                boxShadow: _isDark(context)
                    ? null
                    : [
                        BoxShadow(
                          color: _accent(context).withValues(alpha: 0.22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: _onAccent(context), size: 16),
                  const SizedBox(width: 3),
                  Text(
                    'NEW',
                    style: _mono(
                      context,
                      color: _onAccent(context),
                      size: 9.5,
                    )?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _panel(context),
          border: Border(top: BorderSide(color: _stroke(context))),
        ),
        child: SizedBox(
          height: 82,
          child: Row(
            children: [
              item(tab: _NavTab.home, label: 'Home', icon: Icons.home_outlined),
              item(
                tab: _NavTab.templates,
                label: 'Quotes',
                icon: Icons.description_outlined,
              ),
              newQuoteAction(),
              item(tab: _NavTab.earnings, label: 'Earn', icon: Icons.bar_chart),
              item(tab: _NavTab.me, label: 'Me', icon: Icons.person_outline),
            ],
          ),
        ),
      ),
    );
  }
}

enum _NewQuoteStartFlow { ai, manual }

String _routeForNavTab(_NavTab tab) {
  return switch (tab) {
    _NavTab.home => '/home',
    _NavTab.templates => '/templates',
    _NavTab.earnings => '/earnings',
    _NavTab.me => '/me',
  };
}

Future<void> _showNewQuoteFlowSheet(
  BuildContext context,
  WidgetRef ref,
  _NavTab activeTab,
) async {
  final choice = await showModalBottomSheet<_NewQuoteStartFlow>(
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
                'How do you want to create this quote?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.auto_awesome),
                title: const Text('AI quote'),
                subtitle: const Text('Describe the job and let AI draft it.'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_NewQuoteStartFlow.ai),
              ),
              ListTile(
                leading: const Icon(Icons.edit_note),
                title: const Text('Manual quote'),
                subtitle: const Text('Start with editable line items.'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_NewQuoteStartFlow.manual),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (!context.mounted || choice == null) return;

  ref.read(appFlowControllerProvider).resetQuoteFlow();
  final encodedReturnTo = Uri.encodeComponent(_routeForNavTab(activeTab));
  switch (choice) {
    case _NewQuoteStartFlow.ai:
      context.push('/quotes/new?returnTo=$encodedReturnTo');
    case _NewQuoteStartFlow.manual:
      context.push('/quotes/new?mode=manual&returnTo=$encodedReturnTo');
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: active ? _accent(context) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: active ? _accent(context) : _muted(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _HomeQuoteTile extends StatelessWidget {
  const _HomeQuoteTile({
    required this.quote,
    required this.showDivider,
    required this.onArchive,
    required this.onDelete,
  });

  final _HomeQuote quote;
  final bool showDivider;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: showDivider
              ? BorderSide(color: _stroke(context))
              : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              child: Text(
                quote.id,
                style: _mono(
                  context,
                  color: _muted(context).withValues(alpha: 0.78),
                  size: 10.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 16 * _typeScale(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    quote.customer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _muted(context).withValues(alpha: 0.95),
                      fontSize: 14.5 * _typeScale(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _naira(quote.amount),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 17 * _typeScale(context),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Text(
                      quote.time,
                      style: _mono(
                        context,
                        color: _muted(context).withValues(alpha: 0.82),
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _HomeStatusBadge(
                      label: quote.status,
                      color: quote.statusColor,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: _muted(context).withValues(alpha: 0.8),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'archive':
                    onArchive();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'archive', child: Text('Archive quote')),
                PopupMenuItem(value: 'delete', child: Text('Delete quote')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeStatusBadge extends StatelessWidget {
  const _HomeStatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final foreground = _isDark(context) ? color : QuoteProColors.clientInk;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      color: color.withValues(alpha: _isDark(context) ? 0.2 : 0.55),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: _mono(
              context,
              color: foreground,
              size: 9.5,
            )?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.1),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends ConsumerWidget {
  const _TemplateTile({required this.template});

  final _QuoteTemplate template;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        onTap: () async {
          await ref
              .read(appFlowControllerProvider)
              .openQuoteForPreview(template.source);
          if (!context.mounted) return;
          context.push('/quotes/preview');
        },
        leading: CircleAvatar(
          backgroundColor: template.background,
          child: Text(template.icon, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(template.title),
        subtitle: Text(
          '${template.category} · ${template.items} line items · Used ${template.uses}x',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.event, required this.isLast});

  final _TrackingEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final markerColor = _isDark(context) ? QuoteProColors.primary : event.color;
    final markerForeground = _isDark(context)
        ? QuoteProColors.clientInk
        : Colors.white;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: markerColor,
              foregroundColor: markerForeground,
              child: Icon(event.icon, size: 15),
            ),
            if (!isLast)
              Container(width: 1.5, height: 34, color: _stroke(context)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: _text(context),
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      event.time,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _muted(context),
                        fontSize: 13 * _typeScale(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: _text(context).withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.5 * _typeScale(context),
              ),
            ),
            const Spacer(),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(sub),
          ],
        ),
      ),
    );
  }
}

class _QuoteTemplate {
  const _QuoteTemplate({
    required this.category,
    required this.title,
    required this.items,
    required this.uses,
    required this.icon,
    required this.background,
    required this.source,
  });

  final String category;
  final String title;
  final int items;
  final int uses;
  final String icon;
  final Color background;
  final QuoteDraft source;
}

class _HomeQuote {
  const _HomeQuote({
    required this.id,
    required this.title,
    required this.customer,
    required this.time,
    required this.amount,
    required this.status,
    required this.statusColor,
  });

  final String id;
  final String title;
  final String customer;
  final String time;
  final int amount;
  final String status;
  final Color statusColor;
}

class _TrackingEvent {
  const _TrackingEvent({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;
}
