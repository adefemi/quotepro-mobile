import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'src/app/quotepro_app.dart';
import 'src/config/app_env.dart';
import 'src/config/feature_flags.dart';
import 'src/services/google_sign_in_service.dart';
import 'src/services/push_notification_service.dart';
import 'src/services/quotepro_api_client.dart';
import 'src/services/session_token_repository.dart';
import 'src/services/telemetry_service.dart';
import 'src/state/app_flow_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnv.load();
  await bootstrapPushNotifications();
  await Hive.initFlutter();
  final appBox = await Hive.openBox<dynamic>('quotepro_app');
  final sessionRepo = SecureSessionTokenRepository(appBox);
  await sessionRepo.hydrate();

  final api = HttpQuoteProApiClient.fromEnvironment();
  final telemetry = TelemetryService.fromEnvironment();

  final googleIosClientId = AppEnv.googleIosClientId;
  final googleServerClientId = AppEnv.googleServerClientId;
  final googleSignIn = DefaultGoogleSignInService(
    config: GoogleIdentityServiceConfig(
      iosClientId: googleIosClientId.isEmpty ? null : googleIosClientId,
      serverClientId: googleServerClientId.isEmpty
          ? null
          : googleServerClientId,
    ),
  );
  final featureFlags = FeatureFlags.fromEnvironment();

  Future<void> launchApp() async {
    await telemetry.initializeAnalytics();
    runApp(
      ProviderScope(
        overrides: [
          appBoxProvider.overrideWithValue(appBox),
          quoteProApiClientProvider.overrideWithValue(api),
          telemetryServiceProvider.overrideWithValue(telemetry),
          sessionTokenRepositoryProvider.overrideWithValue(sessionRepo),
          googleSignInServiceProvider.overrideWithValue(googleSignIn),
          featureFlagsProvider.overrideWithValue(featureFlags),
        ],
        child: const QuoteProApp(),
      ),
    );
  }

  final sentryDsn = AppEnv.sentryDsn;
  if (sentryDsn.isNotEmpty) {
    await SentryFlutter.init((options) {
      options.dsn = sentryDsn;
      options.tracesSampleRate = 0.1;
    }, appRunner: launchApp);
  } else {
    await launchApp();
  }
}
