import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider_mobile/src/models/company_profile.dart';
import 'package:provider_mobile/src/models/dashboard_data.dart';
import 'package:provider_mobile/src/models/payout_account.dart';
import 'package:provider_mobile/src/models/provider_notification.dart';
import 'package:provider_mobile/src/models/provider_profile.dart';
import 'package:provider_mobile/src/models/quote_draft.dart';
import 'package:provider_mobile/src/config/feature_flags.dart';
import 'package:provider_mobile/src/services/google_sign_in_service.dart';
import 'package:provider_mobile/src/services/quotepro_api_client.dart';
import 'package:provider_mobile/src/services/session_token_repository.dart';
import 'package:provider_mobile/src/services/telemetry_service.dart';
import 'package:provider_mobile/src/state/app_flow_controller.dart';

class MockBox extends Mock implements Box<dynamic> {}

class MockQuoteProApiClient extends Mock implements QuoteProApiClient {}

class FakeGoogleSignInService implements GoogleSignInService {
  FakeGoogleSignInService({GoogleSignInResult? result, Object? error})
    : _result = result,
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

void stubExtendedApi(MockQuoteProApiClient api) {
  when(() => api.fetchDashboard(token: any(named: 'token'))).thenAnswer(
    (_) async => const DashboardSnapshot(
      paidTotal: 0,
      quoteCount: 0,
      activeCount: 0,
      acceptedCount: 0,
      recentQuotes: [],
    ),
  );
  when(() => api.fetchEarnings(token: any(named: 'token'))).thenAnswer(
    (_) async =>
        const EarningsSnapshot(paidAmount: 0, paidCount: 0, topCustomers: []),
  );
  when(
    () => api.listQuotes(token: any(named: 'token')),
  ).thenAnswer((_) async => <QuoteDraft>[]);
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
  when(
    () => api.fetchQuoteDetail(
      token: any(named: 'token'),
      quoteId: any(named: 'quoteId'),
    ),
  ).thenAnswer(
    (_) async =>
        QuoteDetailResult(quote: QuoteDraft.empty(), timeline: const []),
  );
  when(
    () => api.listNotifications(token: any(named: 'token')),
  ).thenAnswer((_) async => <ProviderNotification>[]);
  when(
    () => api.listNotifications(
      token: any(named: 'token'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => <ProviderNotification>[]);
}

void stubAccountResources(
  MockQuoteProApiClient api, {
  required String token,
  List<CompanyProfile> companies = const [],
  List<PayoutAccount> payoutAccounts = const [],
}) {
  when(
    () => api.listCompanies(token: token),
  ).thenAnswer((_) async => companies);
  when(
    () => api.listPayoutAccounts(token: token),
  ).thenAnswer((_) async => payoutAccounts);
}

void main() {
  late MockBox box;
  late Map<String, dynamic> storage;

  setUp(() {
    box = MockBox();
    storage = <String, dynamic>{};

    when(() => box.get(any())).thenAnswer((invocation) {
      return storage[invocation.positionalArguments.first];
    });

    when(() => box.put(any(), any())).thenAnswer((invocation) async {
      storage[invocation.positionalArguments[0] as String] =
          invocation.positionalArguments[1];
    });

    when(() => box.delete(any())).thenAnswer((invocation) async {
      storage.remove(invocation.positionalArguments[0] as String);
    });
  });

  test('deposit quote requires account before payout setup', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
      featureFlags: const FeatureFlags(phoneVerificationEnabled: true),
    );

    await controller.signIn('google');
    await controller.saveBusinessBasics(
      businessName: 'Tolu Plumbing Services',
      serviceLine: 'Licensed plumber · Lagos',
      customerPhone: '+234 803 221 4490',
    );
    await controller.seedFromTemplate();

    expect(controller.requiresAccountForDeposit, isTrue);
    expect(controller.nextSendRoute, '/account/phone');

    await controller.startPhoneOtp('+2348032214490');
    await controller.verifyPhoneOtp('123456');

    expect(controller.hasAccount, isTrue);
    expect(controller.needsPinSetup, isTrue);
    expect(controller.nextSendRoute, '/account/pin');

    await controller.setAccountPin('2468');

    expect(controller.needsPinSetup, isFalse);
    expect(controller.nextSendRoute, '/setup/payout');

    await controller.savePayout(
      bankName: 'Guaranty Trust Bank',
      bankCode: '058',
      accountNumber: '0123452018',
    );

    expect(controller.nextSendRoute, '/quotes/send');
  });

  test('send-only quotes delay account until send or manage', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.signIn('phone');
    await controller.saveBusinessBasics(
      businessName: 'Tolu Plumbing Services',
      serviceLine: 'Licensed plumber · Lagos',
      customerPhone: '+234 803 221 4490',
    );
    await controller.seedFromTemplate();
    await controller.setCollectDeposit(false);

    expect(controller.nextSendRoute, '/quotes/send');
    expect(controller.hasAccount, isFalse);

    await controller.markQuoteSent(channel: 'link');

    expect(controller.requiresAccountToManageSentQuote, isTrue);
    expect(controller.draft.status, 'sent');
    expect(storage['quote_draft'], containsPair('status', 'sent'));
  });

  test('email quote sends remember recent customer emails', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.markQuoteSent(
      channel: 'email',
      destination: 'Client@Example.com',
    );
    await controller.markQuoteSent(
      channel: 'email',
      destination: 'second@example.com',
    );
    await controller.markQuoteSent(
      channel: 'email',
      destination: 'client@example.com',
    );

    expect(controller.recentCustomerEmails, [
      'client@example.com',
      'second@example.com',
    ]);
    expect(storage['recent_customer_emails'], [
      'client@example.com',
      'second@example.com',
    ]);
  });

  test('notification unread count updates after loading and opening', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    when(() => api.listNotifications(token: 'session-token')).thenAnswer(
      (_) async => [
        ProviderNotification(
          id: 'n1',
          quoteId: 'Q-1',
          kind: 'viewed',
          title: 'Viewed',
          body: 'Client viewed your quote',
          readAt: null,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    when(
      () => api.listNotifications(token: 'session-token', limit: 20),
    ).thenAnswer(
      (_) async => [
        ProviderNotification(
          id: 'n1',
          quoteId: 'Q-1',
          kind: 'viewed',
          title: 'Viewed',
          body: 'Client viewed your quote',
          readAt: null,
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    when(
      () => api.markNotificationRead(
        token: 'session-token',
        notificationId: 'n1',
      ),
    ).thenAnswer((_) async {});

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.signIn('phone');
    await controller.loadNotifications();

    expect(controller.hasUnreadNotifications, isTrue);
    expect(controller.unreadNotificationCount, 1);

    await controller.markNotificationOpened('n1');

    expect(controller.hasUnreadNotifications, isFalse);
    expect(controller.unreadNotificationCount, 0);
  });

  test('deposit toggle preserves active VAT rate', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    final quote = QuoteDraft(
      id: 'Q-123',
      customerName: 'Ada',
      customerLocation: 'Lagos',
      collectDeposit: false,
      items: const [
        QuoteLineItem(
          id: 'item-1',
          title: 'Service work',
          quantityLabel: '1 job',
          unitAmount: 100000,
          totalAmount: 100000,
        ),
      ],
    );
    when(
      () => api.updateQuoteDeposit(
        token: 'session-token',
        quoteId: 'Q-123',
        collectDeposit: true,
      ),
    ).thenAnswer((_) async => quote.copyWith(collectDeposit: true));

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.openQuoteForPreview(quote);
    controller.setVatRate(0.015);

    await controller.setCollectDeposit(true);

    expect(controller.draft.collectDeposit, isTrue);
    expect(controller.draft.vatRate, 0.015);
    expect(controller.draft.vatAmount, 1500);
    expect(controller.draft.totalAmount, 101500);
  });

  test('verified phone signup requires PIN setup', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.signIn('demo');
    await controller.seedFromTemplate();
    await controller.startPhoneOtp('+2348032214490');
    await controller.verifyPhoneOtp('123456');

    expect(controller.hasAccount, isTrue);
    expect(controller.needsPinSetup, isTrue);
    expect(controller.requiresAccountForDeposit, isFalse);

    await controller.setAccountPin('2468');

    expect(controller.needsPinSetup, isFalse);
  });

  test('valid stored account session starts at dashboard', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    storage['signed_in'] = true;
    storage['session_token'] = 'stored-token';
    storage['provider_profile'] = const ProviderProfile(
      businessName: 'Tolu Plumbing Services',
      serviceLine: 'Licensed plumber',
      accountPhone: '+2348032214490',
      hasAccount: true,
      hasPin: true,
    ).toJson();
    when(() => api.getProviderProfile(token: 'stored-token')).thenAnswer(
      (_) async => const ProviderProfile(
        businessName: 'Tolu Plumbing Services',
        serviceLine: 'Licensed plumber',
        accountPhone: '+2348032214490',
        hasAccount: true,
        hasPin: true,
      ),
    );
    stubAccountResources(
      api,
      token: 'stored-token',
      companies: const [
        CompanyProfile(
          id: 'company-1',
          businessName: 'Tolu Plumbing Services',
          serviceLine: 'Licensed plumber',
          isDefault: true,
        ),
      ],
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.validateStoredSession();

    expect(controller.hasAccount, isTrue);
    expect(controller.startupRoute, '/home');
  });

  test('PIN login persists account session and starts at dashboard', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(
      () => api.loginWithPin(phone: '+2348032214490', pin: '2468'),
    ).thenAnswer(
      (_) async => const ApiSession(
        token: 'pin-token',
        provider: ProviderProfile(
          businessName: 'Tolu Plumbing Services',
          serviceLine: 'Licensed plumber',
          accountPhone: '+2348032214490',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubAccountResources(
      api,
      token: 'pin-token',
      companies: const [
        CompanyProfile(
          id: 'company-1',
          businessName: 'Tolu Plumbing Services',
          serviceLine: 'Licensed plumber',
          isDefault: true,
        ),
      ],
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.loginWithPin(phone: '+2348032214490', pin: '2468');

    expect(controller.signedIn, isTrue);
    expect(controller.hasAccount, isTrue);
    expect(controller.hasPin, isTrue);
    expect(controller.startupRoute, '/home');
    expect(storage['session_token'], 'pin-token');
    expect(storage['signed_in'], isTrue);
    expect(storage['provider_profile'], containsPair('hasPin', true));
  });

  test('invalid PIN login leaves user unauthenticated', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(
      () => api.loginWithPin(phone: '+2348032214490', pin: '1357'),
    ).thenThrow(QuoteProApiException(401, 'invalid'));

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    expect(
      () => controller.loginWithPin(phone: '+2348032214490', pin: '1357'),
      throwsA(isA<QuoteProApiException>()),
    );
    expect(controller.signedIn, isFalse);
    expect(storage['session_token'], isNull);
    expect(storage['signed_in'], isNull);
  });

  test('invalid stored account session clears authentication', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    storage['signed_in'] = true;
    storage['session_token'] = 'expired-token';
    storage['provider_profile'] = const ProviderProfile(
      accountPhone: '+2348032214490',
      hasAccount: true,
    ).toJson();
    when(
      () => api.getProviderProfile(token: 'expired-token'),
    ).thenThrow(QuoteProApiException(401, 'expired'));

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.validateStoredSession();

    expect(controller.signedIn, isFalse);
    expect(controller.hasAccount, isFalse);
    expect(controller.startupRoute, '/welcome');
  });

  test(
    'login loads companies and selected company is sent with quote',
    () async {
      final api = MockQuoteProApiClient();
      stubExtendedApi(api);
      when(() => api.createSession(channel: 'phone')).thenAnswer(
        (_) async => const ApiSession(
          token: 'session-token',
          provider: ProviderProfile(
            businessName: 'Tolu Plumbing',
            serviceLine: 'Plumbing',
            hasAccount: true,
            hasPin: true,
          ),
        ),
      );
      stubAccountResources(
        api,
        token: 'session-token',
        companies: const [
          CompanyProfile(
            id: 'company-1',
            businessName: 'Tolu Plumbing',
            serviceLine: 'Plumbing',
            isDefault: true,
          ),
          CompanyProfile(
            id: 'company-2',
            businessName: 'Tolu Electrical',
            serviceLine: 'Electrical',
          ),
        ],
      );
      when(
        () => api.createQuote(
          token: 'session-token',
          companyId: 'company-2',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Wire a new shop',
          collectDeposit: true,
        ),
      ).thenAnswer(
        (_) async => QuoteDraft.empty().copyWith(
          companyId: 'company-2',
          companyName: 'Tolu Electrical',
          companyServiceLine: 'Electrical',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Wire a new shop',
          items: seededLineItems(),
        ),
      );

      final controller = AppFlowController(
        box: box,
        api: api,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );
      await controller.signIn('phone');
      controller.selectCompany('company-2');
      await controller.createDraft(
        customerName: 'Ada',
        customerPhone: '+2348000000000',
        customerLocation: 'Lagos',
        prompt: 'Wire a new shop',
      );

      expect(controller.companies, hasLength(2));
      expect(controller.activeCompanyId, 'company-2');
      expect(controller.draft.companyId, 'company-2');
      verify(
        () => api.createQuote(
          token: 'session-token',
          companyId: 'company-2',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Wire a new shop',
          collectDeposit: true,
        ),
      ).called(1);
    },
  );

  test(
    'AI edit regenerates existing draft instead of creating duplicate',
    () async {
      final api = MockQuoteProApiClient();
      stubExtendedApi(api);
      when(() => api.createSession(channel: 'phone')).thenAnswer(
        (_) async => const ApiSession(
          token: 'session-token',
          provider: ProviderProfile(hasAccount: true, hasPin: true),
        ),
      );
      stubAccountResources(api, token: 'session-token');
      when(
        () => api.createQuote(
          token: 'session-token',
          companyId: any(named: 'companyId'),
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Full bathroom re-piping',
          collectDeposit: true,
        ),
      ).thenAnswer(
        (_) async => QuoteDraft.empty().copyWith(
          id: 'quote-1',
          publicSlug: 'Q-123',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Full bathroom re-piping',
          items: seededLineItems(),
        ),
      );
      when(
        () => api.regenerateQuote(
          token: 'session-token',
          quoteId: 'quote-1',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Use premium PPR pipes',
          collectDeposit: true,
        ),
      ).thenAnswer(
        (_) async => QuoteDraft.empty().copyWith(
          id: 'quote-1',
          publicSlug: 'Q-123',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Use premium PPR pipes',
          jobTitle: 'Premium bathroom re-piping',
          items: seededLineItems(),
        ),
      );

      final controller = AppFlowController(
        box: box,
        api: api,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );
      await controller.signIn('phone');
      await controller.createDraft(
        customerName: 'Ada',
        customerPhone: '+2348000000000',
        customerLocation: 'Lagos',
        prompt: 'Full bathroom re-piping',
      );

      controller.beginAiQuoteEdit();
      await controller.createDraft(
        customerName: 'Ada',
        customerPhone: '+2348000000000',
        customerLocation: 'Lagos',
        prompt: 'Use premium PPR pipes',
      );

      expect(controller.draft.id, 'quote-1');
      expect(controller.draft.jobTitle, 'Premium bathroom re-piping');
      verify(
        () => api.createQuote(
          token: 'session-token',
          companyId: any(named: 'companyId'),
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Full bathroom re-piping',
          collectDeposit: true,
        ),
      ).called(1);
      verify(
        () => api.regenerateQuote(
          token: 'session-token',
          quoteId: 'quote-1',
          customerName: 'Ada',
          customerPhone: '+2348000000000',
          customerLocation: 'Lagos',
          prompt: 'Use premium PPR pipes',
          collectDeposit: true,
        ),
      ).called(1);
    },
  );

  test('archive and delete quote actions refresh quote lists', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    when(
      () => api.archiveQuote(token: 'session-token', quoteId: 'Q-123'),
    ).thenAnswer((_) async {});
    when(
      () => api.deleteQuote(token: 'session-token', quoteId: 'Q-456'),
    ).thenAnswer((_) async {});

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');

    await controller.archiveQuote('Q-123');
    await controller.deleteQuote('Q-456');

    verify(
      () => api.archiveQuote(token: 'session-token', quoteId: 'Q-123'),
    ).called(1);
    verify(
      () => api.deleteQuote(token: 'session-token', quoteId: 'Q-456'),
    ).called(1);
    verify(
      () => api.fetchDashboard(token: 'session-token'),
    ).called(greaterThanOrEqualTo(3));
    verify(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 0,
        search: '',
        serviceLine: null,
      ),
    ).called(2);
  });

  test('home quote tabs request paged filtered quotes', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    final draftQuote = QuoteDraft.empty().copyWith(
      id: 'draft-1',
      status: 'draft',
    );
    when(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'drafts',
        limit: 20,
        offset: 0,
        search: null,
        serviceLine: null,
      ),
    ).thenAnswer(
      (_) async =>
          QuoteListPage(quotes: [draftQuote], total: 21, limit: 20, offset: 0),
    );
    when(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'drafts',
        limit: 20,
        offset: 1,
        search: null,
        serviceLine: null,
      ),
    ).thenAnswer(
      (_) async => QuoteListPage(
        quotes: [draftQuote.copyWith(id: 'draft-2')],
        total: 21,
        limit: 20,
        offset: 1,
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.setHomeQuoteFilter('drafts');
    await controller.loadMoreHomeQuotes();

    expect(controller.homeQuoteFilter, 'drafts');
    expect(controller.homeQuotes.map((quote) => quote.id), [
      'draft-1',
      'draft-2',
    ]);
    expect(controller.homeQuotesTotal, 21);
    verify(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'drafts',
        limit: 20,
        offset: 0,
        search: null,
        serviceLine: null,
      ),
    ).called(1);
    verify(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'drafts',
        limit: 20,
        offset: 1,
        search: null,
        serviceLine: null,
      ),
    ).called(1);
  });

  test('template search and business tabs request paged quotes', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    final plumbingQuote = QuoteDraft.empty().copyWith(
      id: 'quote-1',
      jobTitle: 'Sink repair',
      companyServiceLine: 'Plumbing',
    );
    when(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 0,
        search: 'sink',
        serviceLine: null,
      ),
    ).thenAnswer(
      (_) async => QuoteListPage(
        quotes: [plumbingQuote],
        total: 2,
        limit: 20,
        offset: 0,
        categories: const ['Plumbing'],
      ),
    );
    when(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 0,
        search: 'sink',
        serviceLine: 'Plumbing',
      ),
    ).thenAnswer(
      (_) async => QuoteListPage(
        quotes: [plumbingQuote],
        total: 2,
        limit: 20,
        offset: 0,
        categories: const ['Plumbing'],
      ),
    );
    when(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 1,
        search: 'sink',
        serviceLine: 'Plumbing',
      ),
    ).thenAnswer(
      (_) async => QuoteListPage(
        quotes: [plumbingQuote.copyWith(id: 'quote-2')],
        total: 2,
        limit: 20,
        offset: 1,
        categories: const ['Plumbing'],
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.setTemplateSearch('sink');
    await controller.setTemplateServiceLine('Plumbing');
    await controller.loadMoreTemplates();

    expect(controller.templateSearch, 'sink');
    expect(controller.templateServiceLine, 'Plumbing');
    expect(controller.templateCategories, ['Plumbing']);
    expect(controller.templateQuotes.map((quote) => quote.id), [
      'quote-1',
      'quote-2',
    ]);
    verify(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 0,
        search: 'sink',
        serviceLine: 'Plumbing',
      ),
    ).called(1);
    verify(
      () => api.listQuotePage(
        token: 'session-token',
        filter: 'all',
        limit: 20,
        offset: 1,
        search: 'sink',
        serviceLine: 'Plumbing',
      ),
    ).called(1);
  });

  test('changing default payout updates account state', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubAccountResources(
      api,
      token: 'session-token',
      payoutAccounts: const [
        PayoutAccount(
          id: 'payout-1',
          bankName: 'GTBank',
          accountLast4: '2018',
          isDefault: true,
        ),
        PayoutAccount(
          id: 'payout-2',
          bankName: 'Access Bank',
          accountLast4: '4488',
        ),
      ],
    );
    when(
      () => api.setDefaultPayoutAccount(
        token: 'session-token',
        payoutAccountId: 'payout-2',
      ),
    ).thenAnswer(
      (_) async => const PayoutAccount(
        id: 'payout-2',
        bankName: 'Access Bank',
        accountLast4: '4488',
        isDefault: true,
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.setDefaultPayout('payout-2');

    expect(controller.defaultPayoutAccount?.id, 'payout-2');
    expect(controller.profile.payoutBankName, 'Access Bank');
    expect(controller.profile.payoutAccountLast4, '4488');
  });

  test('updating company details updates local company state', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubAccountResources(
      api,
      token: 'session-token',
      companies: const [
        CompanyProfile(
          id: 'company-1',
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          isDefault: true,
        ),
      ],
    );
    when(
      () => api.updateCompany(
        token: 'session-token',
        companyId: 'company-1',
        businessName: 'Adefemi Consult',
        serviceLine: 'Software / IT services',
        customerPhone: '+2348000000000',
        logoUrl: null,
      ),
    ).thenAnswer(
      (_) async => const CompanyProfile(
        id: 'company-1',
        businessName: 'Adefemi Consult',
        serviceLine: 'Software / IT services',
        customerPhone: '+2348000000000',
        isDefault: true,
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.updateCompany(
      companyId: 'company-1',
      businessName: 'Adefemi Consult',
      serviceLine: 'Software / IT services',
      customerPhone: '+2348000000000',
    );

    expect(controller.activeCompany?.businessName, 'Adefemi Consult');
    expect(controller.activeCompany?.serviceLine, 'Software / IT services');
    expect(
      storage['companies'],
      contains(containsPair('businessName', 'Adefemi Consult')),
    );
  });

  test('uploading company logo updates active company logo url', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubAccountResources(
      api,
      token: 'session-token',
      companies: const [
        CompanyProfile(
          id: 'company-1',
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          isDefault: true,
        ),
      ],
    );
    when(
      () => api.uploadCompanyLogo(
        token: 'session-token',
        companyId: 'company-1',
        filePath: '/tmp/logo.png',
      ),
    ).thenAnswer(
      (_) async => const CompanyProfile(
        id: 'company-1',
        businessName: 'Tolu Plumbing',
        serviceLine: 'Plumbing',
        logoUrl: 'https://cdn.example.com/logo.png',
        isDefault: true,
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.uploadCompanyLogo(
      companyId: 'company-1',
      filePath: '/tmp/logo.png',
    );

    expect(
      controller.activeCompany?.logoUrl,
      'https://cdn.example.com/logo.png',
    );
    expect(
      storage['companies'],
      contains(containsPair('logoUrl', 'https://cdn.example.com/logo.png')),
    );
  });

  test('persists generated line items as hive-safe json maps', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.createDraft(
      customerName: 'Timilehin & CO',
      customerPhone: '894390304990',
      customerLocation: 'USA',
      prompt: 'Building of starlink integration and subjugation',
    );

    final storedDraft = storage['quote_draft'] as Map<String, dynamic>;
    final storedItems = storedDraft['items'] as List<dynamic>;

    expect(storedItems, isNotEmpty);
    expect(storedItems.first, isA<Map<String, dynamic>>());
    expect(storedItems.first, containsPair('title', 'PPR piping · 20mm'));
  });

  test('restores generated line items from hive dynamic maps', () {
    storage['quote_draft'] = <dynamic, dynamic>{
      'id': 'Q-TEST',
      'customerName': 'Timilehin & CO',
      'customerPhone': '894390304990',
      'customerLocation': 'USA',
      'jobTitle': 'Full bathroom re-piping',
      'prompt': 'Building of starlink integration and subjugation',
      'collectDeposit': true,
      'vatRate': 0.075,
      'items': [
        <dynamic, dynamic>{
          'id': 'item-01',
          'title': 'PPR piping · 20mm',
          'quantityLabel': '60 m',
          'unitAmount': 1800,
          'totalAmount': 108000,
        },
      ],
    };

    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    expect(controller.draft.id, 'Q-TEST');
    expect(controller.draft.items.single.title, 'PPR piping · 20mm');
  });

  test(
    'quote templates open existing quote without creating a draft',
    () async {
      final api = MockQuoteProApiClient();
      stubExtendedApi(api);
      when(() => api.createSession(channel: 'phone')).thenAnswer(
        (_) async => const ApiSession(
          token: 'session-token',
          provider: ProviderProfile(
            businessName: 'Tolu Plumbing',
            serviceLine: 'Plumbing',
            hasAccount: true,
            hasPin: true,
          ),
        ),
      );
      stubAccountResources(api, token: 'session-token');
      final template = QuoteDraft.empty().copyWith(
        id: 'Q-TEMPLATE',
        customerName: 'Ada',
        customerPhone: '+2348000000000',
        customerLocation: 'Lagos',
        jobTitle: 'Shop rewiring',
        prompt: 'Wire a new retail shop',
        collectDeposit: false,
        items: seededLineItems(),
      );

      final controller = AppFlowController(
        box: box,
        api: api,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );
      await controller.signIn('phone');
      await controller.seedFromTemplate(template);

      verifyNever(
        () => api.createQuote(
          token: any(named: 'token'),
          companyId: any(named: 'companyId'),
          customerName: any(named: 'customerName'),
          customerPhone: any(named: 'customerPhone'),
          customerLocation: any(named: 'customerLocation'),
          prompt: any(named: 'prompt'),
          collectDeposit: any(named: 'collectDeposit'),
        ),
      );
      verifyNever(
        () => api.createQuoteFromTemplate(
          token: any(named: 'token'),
          companyId: any(named: 'companyId'),
          customerName: any(named: 'customerName'),
          customerPhone: any(named: 'customerPhone'),
          customerLocation: any(named: 'customerLocation'),
          prompt: any(named: 'prompt'),
          jobTitle: any(named: 'jobTitle'),
          description: any(named: 'description'),
          collectDeposit: any(named: 'collectDeposit'),
          items: any(named: 'items'),
        ),
      );
      expect(controller.draft.id, 'Q-TEMPLATE');
      expect(controller.draft.customerName, 'Ada');
      expect(controller.draft.collectDeposit, isFalse);
    },
  );

  test('tap to edit reuses backend edit draft for existing quote', () async {
    final api = MockQuoteProApiClient();
    stubExtendedApi(api);
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(hasAccount: true, hasPin: true),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    final sentQuote = QuoteDraft.empty().copyWith(
      id: 'Q-SENT',
      publicSlug: 'PUB-SENT',
      status: 'sent',
      customerName: 'Ada',
      customerPhone: '+2348000000000',
      customerLocation: 'Lagos',
      jobTitle: 'Shop rewiring',
      prompt: 'Wire a new retail shop',
      items: seededLineItems(),
    );
    final editDraft = sentQuote.copyWith(id: 'Q-DRAFT', status: 'draft');
    when(
      () => api.getOrCreateQuoteEditDraft(
        token: 'session-token',
        quoteId: 'Q-SENT',
      ),
    ).thenAnswer((_) async => editDraft);

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.openQuoteForPreview(sentQuote);

    await controller.ensureEditableDraft();
    await controller.ensureEditableDraft();

    expect(controller.draft.id, 'Q-DRAFT');
    expect(controller.draft.status, 'draft');
    verify(
      () => api.getOrCreateQuoteEditDraft(
        token: 'session-token',
        quoteId: 'Q-SENT',
      ),
    ).called(1);
  });

  test('template load failures are exposed to the UI', () async {
    final api = MockQuoteProApiClient();
    when(() => api.createSession(channel: 'phone')).thenAnswer(
      (_) async => const ApiSession(
        token: 'session-token',
        provider: ProviderProfile(
          businessName: 'Tolu Plumbing',
          serviceLine: 'Plumbing',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubAccountResources(api, token: 'session-token');
    when(() => api.fetchDashboard(token: 'session-token')).thenAnswer(
      (_) async => const DashboardSnapshot(
        paidTotal: 0,
        quoteCount: 0,
        activeCount: 0,
        acceptedCount: 0,
        recentQuotes: [],
      ),
    );
    when(
      () => api.listQuotes(token: 'session-token'),
    ).thenThrow(QuoteProApiException(500, 'boom'));

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );
    await controller.signIn('phone');
    await controller.refreshTemplates();

    expect(controller.templatesLoading, isFalse);
    expect(controller.templatesError, 'Could not load quote templates');
  });

  test('signInWithGoogle exchanges the ID token for a session', () async {
    final api = MockQuoteProApiClient();
    when(
      () => api.signInWithGoogle(
        idToken: 'google-id-token',
        token: any(named: 'token'),
      ),
    ).thenAnswer(
      (_) async => const ApiSession(
        token: 'google-session',
        provider: ProviderProfile(
          businessName: 'Ada Lovelace',
          serviceLine: 'Engineering',
          googleEmail: 'ada@example.com',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubExtendedApi(api);
    stubAccountResources(api, token: 'google-session');
    final googleSignIn = FakeGoogleSignInService(
      result: const GoogleSignInResult(
        idToken: 'google-id-token',
        email: 'ada@example.com',
        displayName: 'Ada Lovelace',
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
      googleSignIn: googleSignIn,
    );

    await controller.signInWithGoogle();

    expect(googleSignIn.signInCalls, 1);
    expect(controller.signedIn, isTrue);
    expect(controller.profile.googleEmail, 'ada@example.com');
    expect(controller.hasAccount, isTrue);
    expect(controller.startupRoute, '/home');
  });

  test('Google-linked accounts skip PIN setup and land on home', () async {
    final api = MockQuoteProApiClient();
    when(
      () => api.signInWithGoogle(
        idToken: 'google-id-token',
        token: any(named: 'token'),
      ),
    ).thenAnswer(
      (_) async => const ApiSession(
        token: 'google-session',
        provider: ProviderProfile(
          businessName: 'Ada Lovelace',
          serviceLine: 'Engineering',
          googleEmail: 'ada@example.com',
          hasAccount: true,
        ),
      ),
    );
    stubExtendedApi(api);
    stubAccountResources(api, token: 'google-session');
    final googleSignIn = FakeGoogleSignInService(
      result: const GoogleSignInResult(
        idToken: 'google-id-token',
        email: 'ada@example.com',
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
      googleSignIn: googleSignIn,
    );

    await controller.signInWithGoogle();

    expect(controller.isGoogleLinked, isTrue);
    expect(controller.hasPin, isFalse);
    expect(controller.needsPinSetup, isFalse);
    expect(controller.startupRoute, '/home');
  });

  test('phone-only accounts without a PIN still need PIN setup', () async {
    final controller = AppFlowController(
      box: box,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
    );

    await controller.signIn('phone');
    await controller.startPhoneOtp('+2348032214490');
    await controller.verifyPhoneOtp('123456');

    expect(controller.isGoogleLinked, isFalse);
    expect(controller.hasPin, isFalse);
    expect(controller.needsPinSetup, isTrue);
  });

  test('signInWithGoogle propagates errors from the Google SDK', () async {
    final api = MockQuoteProApiClient();
    final googleSignIn = FakeGoogleSignInService(
      error: GoogleSignInFailure('user cancelled'),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
      googleSignIn: googleSignIn,
    );

    await expectLater(
      controller.signInWithGoogle(),
      throwsA(isA<GoogleSignInFailure>()),
    );
    expect(controller.signedIn, isFalse);
    verifyNever(
      () => api.signInWithGoogle(
        idToken: any(named: 'idToken'),
        token: any(named: 'token'),
      ),
    );
  });

  test(
    'signInWithGoogle throws when no GoogleSignInService is configured',
    () async {
      final api = MockQuoteProApiClient();
      final controller = AppFlowController(
        box: box,
        api: api,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );

      await expectLater(
        controller.signInWithGoogle(),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('signOut also signs out of Google and clears the session', () async {
    final api = MockQuoteProApiClient();
    when(
      () => api.signInWithGoogle(
        idToken: any(named: 'idToken'),
        token: any(named: 'token'),
      ),
    ).thenAnswer(
      (_) async => const ApiSession(
        token: 'google-session',
        provider: ProviderProfile(
          businessName: 'Ada Lovelace',
          serviceLine: 'Engineering',
          googleEmail: 'ada@example.com',
          hasAccount: true,
          hasPin: true,
        ),
      ),
    );
    stubExtendedApi(api);
    stubAccountResources(api, token: 'google-session');
    final googleSignIn = FakeGoogleSignInService(
      result: const GoogleSignInResult(
        idToken: 'google-id-token',
        email: 'ada@example.com',
      ),
    );

    final controller = AppFlowController(
      box: box,
      api: api,
      telemetry: TelemetryService.fromEnvironment(),
      sessionTokens: HiveOnlySessionTokenRepository(box),
      googleSignIn: googleSignIn,
    );

    await controller.signInWithGoogle();
    await controller.signOut();

    expect(googleSignIn.signOutCalls, 1);
    expect(controller.signedIn, isFalse);
    expect(controller.profile.googleEmail, isNull);
  });

  test(
    'startPhoneOtp returns the API result and stores the pending phone',
    () async {
      final api = MockQuoteProApiClient();
      when(() => api.startPhoneOtp(phone: '+2348032214490')).thenAnswer(
        (_) async => const OtpStartResult(
          phone: '+2348032214490',
          expiresAt: '2026-05-13T09:00:00.000Z',
          channel: 'whatsapp',
          delivered: true,
        ),
      );
      stubExtendedApi(api);
      stubAccountResources(api, token: 'session-token');
      when(() => api.createSession(channel: 'demo')).thenAnswer(
        (_) async => const ApiSession(
          token: 'session-token',
          provider: ProviderProfile(),
        ),
      );

      final controller = AppFlowController(
        box: box,
        api: api,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );
      await controller.signIn('demo');

      final result = await controller.startPhoneOtp('+2348032214490');

      expect(result.delivered, isTrue);
      expect(result.code, isNull);
      expect(controller.pendingPhone, '+2348032214490');
    },
  );

  group('feature flag: phoneVerificationEnabled', () {
    test('defaults to false and routes account setup to /sign-in', () {
      final controller = AppFlowController(
        box: box,
        telemetry: TelemetryService.fromEnvironment(),
        sessionTokens: HiveOnlySessionTokenRepository(box),
      );

      expect(controller.phoneVerificationEnabled, isFalse);
      expect(controller.accountSetupRoute, '/sign-in');
    });

    test(
      'when enabled, account setup goes to /account/phone for legacy flow',
      () {
        final controller = AppFlowController(
          box: box,
          telemetry: TelemetryService.fromEnvironment(),
          sessionTokens: HiveOnlySessionTokenRepository(box),
          featureFlags: const FeatureFlags(phoneVerificationEnabled: true),
        );

        expect(controller.phoneVerificationEnabled, isTrue);
        expect(controller.accountSetupRoute, '/account/phone');
      },
    );

    test(
      'nextSendRoute redirects deposit users to /sign-in when disabled',
      () async {
        final controller = AppFlowController(
          box: box,
          telemetry: TelemetryService.fromEnvironment(),
          sessionTokens: HiveOnlySessionTokenRepository(box),
        );

        await controller.signIn('demo');
        await controller.saveBusinessBasics(
          businessName: 'Tolu Plumbing Services',
          serviceLine: 'Licensed plumber · Lagos',
          customerPhone: '+234 803 221 4490',
        );
        await controller.seedFromTemplate();

        expect(controller.requiresAccountForDeposit, isTrue);
        expect(controller.nextSendRoute, '/sign-in');
      },
    );
  });
}
