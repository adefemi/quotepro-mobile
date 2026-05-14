import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../config/app_env.dart';

class TelemetryService {
  TelemetryService._({
    required String posthogKey,
    required String posthogHost,
    required String sentryDsn,
  }) : _posthogKey = posthogKey,
       _posthogHost = posthogHost,
       _sentryDsn = sentryDsn;

  factory TelemetryService.fromEnvironment() {
    return TelemetryService._(
      posthogKey: AppEnv.posthogApiKey,
      posthogHost: AppEnv.posthogHost,
      sentryDsn: AppEnv.sentryDsn,
    );
  }

  final String _posthogKey;
  final String _posthogHost;
  final String _sentryDsn;

  bool get _hasPosthog => _posthogKey.isNotEmpty;

  bool get hasSentryConfigured => _sentryDsn.isNotEmpty;

  Future<void> initializeAnalytics() async {
    if (_hasPosthog) {
      final config = PostHogConfig(_posthogKey);
      config.host = _posthogHost;
      config.captureApplicationLifecycleEvents = true;
      await Posthog().setup(config);
    }
  }

  Future<void> track(String event, {Map<String, Object>? properties}) async {
    if (!_hasPosthog) {
      return;
    }

    await Posthog().capture(eventName: event, properties: properties);
  }

  Future<void> captureException(Object error, StackTrace stackTrace) async {
    if (!hasSentryConfigured) {
      return;
    }

    await Sentry.captureException(error, stackTrace: stackTrace);
  }
}
