import 'package:go_router/go_router.dart';

import '../screens/flow_screens.dart';
import '../screens/notifications_screen.dart';
import '../state/app_flow_controller.dart';

GoRouter buildRouter(AppFlowController controller) {
  return GoRouter(
    initialLocation: controller.startupRoute,
    refreshListenable: controller,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final accountSetupRoute = controller.accountSetupRoute;
      final inQuoteArea =
          location == '/business-basics' ||
          location.startsWith('/companies') ||
          location == '/account/phone' ||
          location == '/account/pin' ||
          location.startsWith('/quotes');
      final accountArea =
          location == '/setup/payout' ||
          location == '/home' ||
          location == '/me' ||
          location == '/settings' ||
          location == '/notifications' ||
          location == '/templates' ||
          location == '/earnings';

      if (location == '/account/phone' &&
          !controller.phoneVerificationEnabled) {
        return controller.signedIn && controller.hasAccount
            ? '/home'
            : '/sign-in';
      }

      if ((inQuoteArea || accountArea) && !controller.signedIn) {
        return '/welcome';
      }

      if (location == '/welcome' &&
          controller.signedIn &&
          controller.hasAccount) {
        return '/home';
      }

      if (location == '/sign-in' &&
          controller.signedIn &&
          controller.hasAccount &&
          !controller.needsPinSetup) {
        return '/home';
      }

      if (controller.signedIn &&
          controller.hasAccount &&
          controller.needsPinSetup &&
          location != '/account/pin') {
        return '/account/pin';
      }

      if (location == '/account/pin' && !controller.hasAccount) {
        return accountSetupRoute;
      }

      if (location == '/account/pin' &&
          !controller.needsPinSetup &&
          state.uri.queryParameters['mode'] != 'change') {
        return controller.nextAccountRoute;
      }

      if (accountArea && !controller.hasAccount) {
        return accountSetupRoute;
      }

      if (location == '/setup/payout' && controller.requiresAccountForDeposit) {
        return accountSetupRoute;
      }

      if (location == '/quotes/send' && controller.requiresAccountForDeposit) {
        return accountSetupRoute;
      }

      if (location == '/quotes/send' && controller.needsPayoutForDraft) {
        return '/setup/payout';
      }

      if (location == '/setup/payout' &&
          controller.defaultPayoutAccount != null) {
        return '/quotes/send';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/business-basics',
        builder: (context, state) => const BusinessBasicsScreen(),
      ),
      GoRoute(
        path: '/companies/new',
        builder: (context, state) => AddCompanyScreen(
          returnTo: state.uri.queryParameters['returnTo'] ?? '/me',
        ),
      ),
      GoRoute(
        path: '/companies/:companyId/edit',
        builder: (context, state) => EditCompanyScreen(
          companyId: state.pathParameters['companyId']!,
          returnTo: state.uri.queryParameters['returnTo'] ?? '/me',
        ),
      ),
      GoRoute(
        path: '/quotes/new',
        builder: (context, state) => NewQuoteScreen(
          returnTo: state.uri.queryParameters['returnTo'],
          mode: state.uri.queryParameters['mode'],
        ),
      ),
      GoRoute(
        path: '/quotes/preview',
        builder: (context, state) => QuotePreviewScreen(
          startInManualMode: state.uri.queryParameters['mode'] == 'manual',
        ),
      ),
      GoRoute(
        path: '/quotes/send',
        builder: (context, state) => const SendQuoteScreen(),
      ),
      GoRoute(
        path: '/quotes/sent',
        builder: (context, state) => const QuoteSentScreen(),
      ),
      GoRoute(
        path: '/account/phone',
        builder: (context, state) => const AccountPhoneScreen(),
      ),
      GoRoute(
        path: '/account/pin',
        builder: (context, state) => AccountPinScreen(
          isChangingPin: state.uri.queryParameters['mode'] == 'change',
          returnTo: state.uri.queryParameters['returnTo'],
        ),
      ),
      GoRoute(
        path: '/setup/payout',
        builder: (context, state) => const PayoutSetupScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/me', builder: (context, state) => const MeScreen()),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AccountSettingsScreen(),
      ),
      GoRoute(
        path: '/templates',
        builder: (context, state) => const TemplatesScreen(),
      ),
      GoRoute(
        path: '/quotes/tracking',
        builder: (context, state) =>
            QuoteTrackingScreen(quoteRef: state.uri.queryParameters['id']),
      ),
      GoRoute(
        path: '/earnings',
        builder: (context, state) => const EarningsScreen(),
      ),
    ],
  );
}
