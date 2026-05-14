import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../design/quotepro_design_tokens.dart';
import '../design/theme.dart';
import '../services/push_navigation.dart';
import '../services/push_notification_service.dart';
import '../state/app_flow_controller.dart';
import 'router.dart';

class QuoteProApp extends ConsumerStatefulWidget {
  const QuoteProApp({super.key});

  @override
  ConsumerState<QuoteProApp> createState() => _QuoteProAppState();
}

class _QuoteProAppState extends ConsumerState<QuoteProApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(ref.read(appFlowControllerProvider));
    PushNavigation.router = _router;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleInitialPushMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appFlowControllerProvider);

    return MaterialApp.router(
      title: 'QuotePro',
      debugShowCheckedModeBanner: false,
      theme: buildQuoteProTheme(Brightness.light),
      darkTheme: buildQuoteProTheme(Brightness.dark),
      themeMode: controller.themeMode,
      routerConfig: _router,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        final isDark = brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                  .copyWith(
                    statusBarColor: Colors.transparent,
                    systemNavigationBarColor: isDark
                        ? QuoteProColors.graphite
                        : QuoteProColors.lightBackground,
                    systemNavigationBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
