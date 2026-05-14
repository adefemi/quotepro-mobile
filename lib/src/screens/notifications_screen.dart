import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../design/quotepro_design_tokens.dart';
import '../models/provider_notification.dart';
import '../state/app_flow_controller.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<ProviderNotification>? _items;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  Future<void> _load() async {
    final controller = ref.read(appFlowControllerProvider);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await controller.loadNotifications();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _onTap(ProviderNotification item) async {
    final controller = ref.read(appFlowControllerProvider);
    if (item.isUnread) {
      await controller.markNotificationOpened(item.id);
      if (mounted) {
        setState(() {
          _items = [
            for (final existing in _items ?? const <ProviderNotification>[])
              existing.id == item.id
                  ? existing.copyWith(readAt: DateTime.now())
                  : existing,
          ];
        });
      }
    }
    final quoteId = item.quoteId;
    if (quoteId != null && quoteId.isNotEmpty && mounted) {
      context.go('/quotes/tracking?id=${Uri.encodeComponent(quoteId)}');
    }
  }

  Future<void> _deleteNotification(ProviderNotification item) async {
    if (item.isUnread) {
      return;
    }

    final controller = ref.read(appFlowControllerProvider);
    final previousItems = _items ?? const <ProviderNotification>[];
    setState(() {
      _items = [
        for (final existing in previousItems)
          if (existing.id != item.id) existing,
      ];
    });

    try {
      await controller.deleteNotification(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notification deleted.')));
    } catch (_) {
      if (!mounted) return;
      setState(() => _items = previousItems);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete notification.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/home');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back to dashboard',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/home'),
          ),
          title: const Text('Notifications'),
        ),
        body: RefreshIndicator(
          onRefresh: _load,
          child: _buildBody(context, scheme, titleStyle),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme scheme,
    TextStyle? titleStyle,
  ) {
    if (_loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            kDebugMode
                ? 'Could not load notifications.\n$_error'
                : 'Could not load notifications.',
            style: titleStyle,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _load, child: const Text('Retry')),
        ],
      );
    }

    final items = _items ?? const <ProviderNotification>[];

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [_NotificationsEmptyState(onRefresh: _load)],
      );
    }

    final dateFormat = DateFormat.MMMd().add_jm();

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        color: Theme.of(context).brightness == Brightness.dark
            ? QuoteProColors.line
            : QuoteProColors.lightLine,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          leading: item.isUnread
              ? Icon(Icons.circle, color: scheme.primary, size: 10)
              : const SizedBox(width: 10),
          title: Text(
            item.title,
            style: titleStyle?.copyWith(
              fontWeight: item.isUnread ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(item.body),
              const SizedBox(height: 6),
              Text(
                dateFormat.format(item.createdAt.toLocal()),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          trailing: item.isUnread
              ? null
              : IconButton(
                  tooltip: 'Delete notification',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteNotification(item),
                ),
          onTap: () => _onTap(item),
        );
      },
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final line = isDark ? QuoteProColors.line : QuoteProColors.lightLine;
    final panel = isDark
        ? QuoteProColors.graphiteRaised
        : QuoteProColors.lightSurface;
    final elevated = isDark
        ? QuoteProColors.graphiteElevated
        : const Color(0xFFF6F6F6);
    final muted = isDark ? QuoteProColors.ink60 : QuoteProColors.lightMuted;
    final foreground = scheme.onSurface;
    final accent = isDark
        ? QuoteProColors.primary
        : QuoteProColors.lightPrimary;
    final accentSurface = accent.withValues(alpha: isDark ? 0.14 : 0.1);
    final accentBorder = accent.withValues(alpha: isDark ? 0.42 : 0.34);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(QuoteProRadius.lg),
            border: Border.all(color: line),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [elevated, panel],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: accentSurface,
                      borderRadius: BorderRadius.circular(QuoteProRadius.md),
                      border: Border.all(color: accentBorder),
                    ),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      color: accent,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All quiet for now',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 25,
                            height: 1.02,
                            color: foreground,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Your next quote moment will land here.',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'When a customer views, accepts, or pays a deposit, you will see it here with the quote and next step.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: muted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              _EmptySignalRow(
                icon: Icons.visibility_outlined,
                label: 'Quote viewed',
                color: QuoteProColors.amber,
                foreground: foreground,
                muted: muted,
                border: line,
              ),
              const SizedBox(height: 10),
              _EmptySignalRow(
                icon: Icons.check_circle_outline,
                label: 'Quote accepted',
                color: QuoteProColors.purple,
                foreground: foreground,
                muted: muted,
                border: line,
              ),
              const SizedBox(height: 10),
              _EmptySignalRow(
                icon: Icons.payments_outlined,
                label: 'Deposit paid',
                color: QuoteProColors.whatsapp,
                foreground: foreground,
                muted: muted,
                border: line,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => onRefresh(),
          icon: const Icon(Icons.refresh),
          label: const Text('Check again'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Back to dashboard'),
        ),
      ],
    );
  }
}

class _EmptySignalRow extends StatelessWidget {
  const _EmptySignalRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.foreground,
    required this.muted,
    required this.border,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color foreground;
  final Color muted;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(QuoteProRadius.md),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            'COMING IN',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
