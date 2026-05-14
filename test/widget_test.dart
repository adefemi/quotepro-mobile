import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';

import 'package:provider_mobile/src/app/quotepro_app.dart';
import 'package:provider_mobile/src/config/feature_flags.dart';
import 'package:provider_mobile/src/models/dashboard_data.dart';
import 'package:provider_mobile/src/models/provider_profile.dart';
import 'package:provider_mobile/src/services/google_sign_in_service.dart';
import 'package:provider_mobile/src/services/quotepro_api_client.dart';
import 'package:provider_mobile/src/services/session_token_repository.dart';
import 'package:provider_mobile/src/services/telemetry_service.dart';
import 'package:provider_mobile/src/state/app_flow_controller.dart';

class MockBox extends Mock implements Box<dynamic> {}

class MockQuoteProApiClient extends Mock implements QuoteProApiClient {}

class FakeGoogleSignInService implements GoogleSignInService {
  FakeGoogleSignInService({
    GoogleSignInResult? result,
    Object? error,
  }) : _result = result,
       _error = error;

  final GoogleSignInResult? _result;
  final Object? _error;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  Future<GoogleSignInResult> signIn() async {
    signInCalls++;
    if (_error != null) {
      throw _error;
    }
    if (_result == null) {
      throw GoogleSignInFailure('No result configured for fake.');
    }
    return _result;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

void _stubBox(MockBox box, Map<String, dynamic> storage) {
  when(() => box.get(any())).thenAnswer((invocation) {
    return storage[invocation.positionalArguments.first];
  });

  when(() => box.put(any(), any())).thenAnswer((invocation) async {
    storage[invocation.positionalArguments[0] as String] =
        invocation.positionalArguments[1];
  });
  when(() => box.delete(any())).thenAnswer((invocation) async {
    storage.remove(invocation.positionalArguments.first);
  });
}

void _stubDashboard(MockQuoteProApiClient api) {
  when(
    () => api.listCompanies(token: any(named: 'token')),
  ).thenAnswer((_) async => const []);
  when(() => api.fetchDashboard(token: any(named: 'token'))).thenAnswer(
    (_) async => const DashboardSnapshot(
      paidTotal: 0,
      quoteCount: 0,
      activeCount: 0,
      acceptedCount: 0,
      recentQuotes: [],
    ),
  );
  when(
    () => api.listQuotePage(
      token: any(named: 'token'),
      filter: any(named: 'filter'),
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
      search: any(named: 'search'),
      serviceLine: any(named: 'serviceLine'),
    ),
  ).thenAnswer(
    (_) async => const QuoteListPage(
      quotes: [],
      total: 0,
      limit: 20,
      offset: 0,
      categories: [],
    ),
  );
}

void main() {
  testWidgets('Try Demo CTA starts the provider setup flow', (tester) async {
    final box = MockBox();
    final api = MockQuoteProApiClient();
    final storage = <String, dynamic>{};
    final view = tester.view;

    _stubBox(box, storage);
    when(() => api.createSession(channel: 'demo')).thenAnswer(
      (_) async =>
          const ApiSession(token: 'session-token', provider: ProviderProfile()),
    );
    _stubDashboard(api);

    view.devicePixelRatio = 1;
    view.physicalSize = const Size(430, 1200);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBoxProvider.overrideWithValue(box),
          telemetryServiceProvider.overrideWithValue(
            TelemetryService.fromEnvironment(),
          ),
          quoteProApiClientProvider.overrideWithValue(api),
          sessionTokenRepositoryProvider.overrideWithValue(
            HiveOnlySessionTokenRepository(box),
          ),
          googleSignInServiceProvider.overrideWithValue(
            FakeGoogleSignInService(),
          ),
        ],
        child: const QuoteProApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('TRY DEMO'));
    await tester.pumpAndSettle();

    expect(find.text('BUSINESS NAME'), findsOneWidget);
    expect(find.text('Tell clients\nwho you are.'), findsOneWidget);
  });

  testWidgets('Continue with Google signs in via Google and lands on home', (
    tester,
  ) async {
    final box = MockBox();
    final api = MockQuoteProApiClient();
    final storage = <String, dynamic>{};
    final view = tester.view;
    final googleSignIn = FakeGoogleSignInService(
      result: const GoogleSignInResult(
        idToken: 'google-id-token-value',
        email: 'ada@example.com',
        displayName: 'Ada Lovelace',
      ),
    );

    _stubBox(box, storage);
    when(
      () => api.signInWithGoogle(idToken: any(named: 'idToken'), token: any(named: 'token')),
    ).thenAnswer(
      (_) async => const ApiSession(
        token: 'google-session-token',
        provider: ProviderProfile(
          businessName: 'Ada Lovelace',
          serviceLine: 'Engineering',
          googleEmail: 'ada@example.com',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    _stubDashboard(api);
    when(() => api.listPayoutAccounts(token: any(named: 'token'))).thenAnswer(
      (_) async => const [],
    );

    view.devicePixelRatio = 1;
    view.physicalSize = const Size(430, 1200);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBoxProvider.overrideWithValue(box),
          telemetryServiceProvider.overrideWithValue(
            TelemetryService.fromEnvironment(),
          ),
          quoteProApiClientProvider.overrideWithValue(api),
          sessionTokenRepositoryProvider.overrideWithValue(
            HiveOnlySessionTokenRepository(box),
          ),
          googleSignInServiceProvider.overrideWithValue(googleSignIn),
        ],
        child: const QuoteProApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONTINUE WITH GOOGLE'));
    await tester.pumpAndSettle();

    expect(googleSignIn.signInCalls, 1);
    verify(
      () => api.signInWithGoogle(
        idToken: 'google-id-token-value',
        token: any(named: 'token'),
      ),
    ).called(1);
  });

  testWidgets('Continue with Google surfaces an error when Google fails', (
    tester,
  ) async {
    final box = MockBox();
    final api = MockQuoteProApiClient();
    final storage = <String, dynamic>{};
    final view = tester.view;
    final googleSignIn = FakeGoogleSignInService(
      error: GoogleSignInFailure('User cancelled sign in.'),
    );

    _stubBox(box, storage);
    _stubDashboard(api);

    view.devicePixelRatio = 1;
    view.physicalSize = const Size(430, 1200);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBoxProvider.overrideWithValue(box),
          telemetryServiceProvider.overrideWithValue(
            TelemetryService.fromEnvironment(),
          ),
          quoteProApiClientProvider.overrideWithValue(api),
          sessionTokenRepositoryProvider.overrideWithValue(
            HiveOnlySessionTokenRepository(box),
          ),
          googleSignInServiceProvider.overrideWithValue(googleSignIn),
        ],
        child: const QuoteProApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONTINUE WITH GOOGLE'));
    await tester.pumpAndSettle();

    expect(find.text('User cancelled sign in.'), findsOneWidget);
    verifyNever(
      () => api.signInWithGoogle(
        idToken: any(named: 'idToken'),
        token: any(named: 'token'),
      ),
    );
  });

  testWidgets(
    'Welcome hides phone log-in CTA when phone verification is disabled',
    (tester) async {
      final box = MockBox();
      final api = MockQuoteProApiClient();
      final storage = <String, dynamic>{};
      final view = tester.view;

      _stubBox(box, storage);
      _stubDashboard(api);

      view.devicePixelRatio = 1;
      view.physicalSize = const Size(430, 1200);
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBoxProvider.overrideWithValue(box),
            telemetryServiceProvider.overrideWithValue(
              TelemetryService.fromEnvironment(),
            ),
            quoteProApiClientProvider.overrideWithValue(api),
            sessionTokenRepositoryProvider.overrideWithValue(
              HiveOnlySessionTokenRepository(box),
            ),
            googleSignInServiceProvider.overrideWithValue(
              FakeGoogleSignInService(),
            ),
          ],
          child: const QuoteProApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CONTINUE WITH GOOGLE'), findsOneWidget);
      expect(find.text('TRY DEMO'), findsOneWidget);
      expect(
        find.textContaining('Log in with phone', findRichText: true),
        findsNothing,
      );
    },
  );

  testWidgets('Welcome shows phone log-in CTA when phone verification enabled', (
    tester,
  ) async {
    final box = MockBox();
    final api = MockQuoteProApiClient();
    final storage = <String, dynamic>{};
    final view = tester.view;

    _stubBox(box, storage);
    _stubDashboard(api);

    view.devicePixelRatio = 1;
    view.physicalSize = const Size(430, 1200);
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBoxProvider.overrideWithValue(box),
          telemetryServiceProvider.overrideWithValue(
            TelemetryService.fromEnvironment(),
          ),
          quoteProApiClientProvider.overrideWithValue(api),
          sessionTokenRepositoryProvider.overrideWithValue(
            HiveOnlySessionTokenRepository(box),
          ),
          googleSignInServiceProvider.overrideWithValue(
            FakeGoogleSignInService(),
          ),
          featureFlagsProvider.overrideWithValue(
            const FeatureFlags(phoneVerificationEnabled: true),
          ),
        ],
        child: const QuoteProApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Log in with phone', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets(
    'Sign-in screen is Google-only when phone verification is disabled',
    (tester) async {
      final box = MockBox();
      final api = MockQuoteProApiClient();
      final storage = <String, dynamic>{};
      final view = tester.view;

      _stubBox(box, storage);
      _stubDashboard(api);

      view.devicePixelRatio = 1;
      view.physicalSize = const Size(430, 1200);
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBoxProvider.overrideWithValue(box),
            telemetryServiceProvider.overrideWithValue(
              TelemetryService.fromEnvironment(),
            ),
            quoteProApiClientProvider.overrideWithValue(api),
            sessionTokenRepositoryProvider.overrideWithValue(
              HiveOnlySessionTokenRepository(box),
            ),
            googleSignInServiceProvider.overrideWithValue(
              FakeGoogleSignInService(),
            ),
          ],
          child: const QuoteProApp(),
        ),
      );
      await tester.pumpAndSettle();

      final router = GoRouter.of(
        tester.element(find.text('CONTINUE WITH GOOGLE').first),
      );
      router.go('/sign-in');
      await tester.pumpAndSettle();

      expect(find.text('CONTINUE WITH GOOGLE'), findsOneWidget);
      expect(find.text('LOG IN'), findsNothing);
      expect(find.text('PHONE NUMBER'), findsNothing);
      expect(find.text('4-DIGIT PIN'), findsNothing);
    },
  );

  testWidgets(
    'Sign-in screen shows phone+PIN form when phone verification enabled',
    (tester) async {
      final box = MockBox();
      final api = MockQuoteProApiClient();
      final storage = <String, dynamic>{};
      final view = tester.view;

      _stubBox(box, storage);
      _stubDashboard(api);

      view.devicePixelRatio = 1;
      view.physicalSize = const Size(430, 1200);
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBoxProvider.overrideWithValue(box),
            telemetryServiceProvider.overrideWithValue(
              TelemetryService.fromEnvironment(),
            ),
            quoteProApiClientProvider.overrideWithValue(api),
            sessionTokenRepositoryProvider.overrideWithValue(
              HiveOnlySessionTokenRepository(box),
            ),
            googleSignInServiceProvider.overrideWithValue(
              FakeGoogleSignInService(),
            ),
            featureFlagsProvider.overrideWithValue(
              const FeatureFlags(phoneVerificationEnabled: true),
            ),
          ],
          child: const QuoteProApp(),
        ),
      );
      await tester.pumpAndSettle();

      final router = GoRouter.of(
        tester.element(find.text('CONTINUE WITH GOOGLE').first),
      );
      router.go('/sign-in');
      await tester.pumpAndSettle();

      expect(find.text('CONTINUE WITH GOOGLE'), findsOneWidget);
      expect(find.text('LOG IN'), findsOneWidget);
      expect(find.text('PHONE NUMBER'), findsOneWidget);
      expect(find.text('4-DIGIT PIN'), findsOneWidget);
    },
  );
}
