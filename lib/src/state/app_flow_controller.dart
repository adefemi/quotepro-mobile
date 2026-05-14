import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/company_profile.dart';
import '../models/dashboard_data.dart';
import '../models/payout_account.dart';
import '../models/payout_account_resolution.dart';
import '../models/payout_bank.dart';
import '../models/provider_profile.dart';
import '../models/quote_draft.dart';
import '../models/provider_notification.dart';
import '../config/feature_flags.dart';
import '../services/google_sign_in_service.dart';
import '../services/push_notification_service.dart';
import '../services/quotepro_api_client.dart';
import '../services/session_token_repository.dart';
import '../services/telemetry_service.dart';

const _draftKey = 'quote_draft';
const _profileKey = 'provider_profile';
const _signedInKey = 'signed_in';
const _sentKey = 'quote_sent';
const _eventsKey = 'analytics_events';
const _pendingPhoneKey = 'pending_phone';
const _companiesKey = 'companies';
const _activeCompanyIdKey = 'active_company_id';
const _payoutAccountsKey = 'payout_accounts';
const _themeModeKey = 'theme_mode';
const _vatRateKey = 'vat_rate';
const _recentCustomerEmailsKey = 'recent_customer_emails';
const _notificationPromptDoneKey = 'notification_prompt_done';
const _homeQuotePageSize = 20;
const _templateQuotePageSize = 20;

final sessionTokenRepositoryProvider = Provider<SessionTokenRepository>((ref) {
  final box = ref.watch(appBoxProvider);
  return HiveOnlySessionTokenRepository(box);
});

final googleSignInServiceProvider = Provider<GoogleSignInService>((ref) {
  throw UnimplementedError(
    'googleSignInServiceProvider must be overridden at bootstrap',
  );
});

final appFlowControllerProvider = ChangeNotifierProvider<AppFlowController>((
  ref,
) {
  final box = ref.watch(appBoxProvider);
  final api = ref.watch(quoteProApiClientProvider);
  final telemetry = ref.watch(telemetryServiceProvider);
  final sessionTokens = ref.watch(sessionTokenRepositoryProvider);
  final googleSignIn = ref.watch(googleSignInServiceProvider);
  final featureFlags = ref.watch(featureFlagsProvider);
  return AppFlowController(
    box: box,
    api: api,
    telemetry: telemetry,
    sessionTokens: sessionTokens,
    googleSignIn: googleSignIn,
    featureFlags: featureFlags,
  );
});

final appBoxProvider = Provider<Box<dynamic>>((ref) {
  throw UnimplementedError('appBoxProvider must be overridden at bootstrap');
});

final telemetryServiceProvider = Provider<TelemetryService>((ref) {
  throw UnimplementedError(
    'telemetryServiceProvider must be overridden at bootstrap',
  );
});

final quoteProApiClientProvider = Provider<QuoteProApiClient>((ref) {
  throw UnimplementedError(
    'quoteProApiClientProvider must be overridden at bootstrap',
  );
});

class AppFlowController extends ChangeNotifier {
  AppFlowController({
    required Box<dynamic> box,
    QuoteProApiClient api = const OfflineQuoteProApiClient(),
    required TelemetryService telemetry,
    required SessionTokenRepository sessionTokens,
    GoogleSignInService? googleSignIn,
    FeatureFlags featureFlags = const FeatureFlags(),
  }) : _sessionTokens = sessionTokens,
       _box = box,
       _api = api,
       _telemetry = telemetry,
       _googleSignIn = googleSignIn,
       _featureFlags = featureFlags {
    _restore();
    _pushNotificationSubscription = pushNotificationEvents.listen((_) {
      unawaited(refreshUnreadNotifications());
    });
    unawaited(validateStoredSession());
  }

  final Box<dynamic> _box;
  final QuoteProApiClient _api;
  final TelemetryService _telemetry;
  final SessionTokenRepository _sessionTokens;
  final GoogleSignInService? _googleSignIn;
  final FeatureFlags _featureFlags;
  late final StreamSubscription<Map<String, dynamic>>
  _pushNotificationSubscription;

  FeatureFlags get featureFlags => _featureFlags;
  bool get phoneVerificationEnabled => _featureFlags.phoneVerificationEnabled;

  /// Route the user should be sent to when an account is required.
  ///
  /// When phone verification is disabled, the only path to a real account is
  /// Google sign-in, so we send users to `/sign-in` instead of the phone OTP
  /// screen.
  String get accountSetupRoute =>
      _featureFlags.phoneVerificationEnabled ? '/account/phone' : '/sign-in';

  @override
  void dispose() {
    unawaited(_pushNotificationSubscription.cancel());
    super.dispose();
  }

  ProviderProfile _profile = const ProviderProfile();
  QuoteDraft _draft = QuoteDraft.empty();
  bool _regenerateExistingDraft = false;
  String _aiEditMode = 'replace';
  bool _signedIn = false;
  bool _quoteSent = false;
  DashboardSnapshot? _dashboard;
  bool _dashboardLoading = false;
  String? _dashboardError;
  String _homeQuoteFilter = 'all';
  List<QuoteDraft> _homeQuotes = const [];
  int _homeQuotesTotal = 0;
  bool _homeQuotesLoading = false;
  bool _homeQuotesLoadingMore = false;
  String? _homeQuotesError;
  EarningsSnapshot? _earnings;
  bool _earningsLoading = false;
  String? _earningsError;
  List<QuoteDraft> _templateQuotes = const [];
  int _templateQuotesTotal = 0;
  String _templateSearch = '';
  String? _templateServiceLine;
  List<String> _templateCategories = const [];
  bool _templatesLoading = false;
  bool _templatesLoadingMore = false;
  String? _templatesError;
  QuoteDetailResult? _quoteDetail;
  bool _quoteDetailLoading = false;
  String? _quoteDetailError;
  int _unreadNotificationCount = 0;

  String? get _token => _sessionTokens.token;
  String? _pendingPhone;
  String? _activeCompanyId;
  List<CompanyProfile> _companies = const [];
  List<PayoutAccount> _payoutAccounts = const [];
  List<PayoutBank> _payoutBanks = const [];
  List<String> _recentCustomerEmails = const [];
  ThemeMode _themeMode = ThemeMode.system;
  double _vatRate = 0.075;
  final List<String> _events = [];

  ProviderProfile get profile => _profile;
  QuoteDraft get draft => _draft;
  List<CompanyProfile> get companies => List.unmodifiable(_companies);
  List<PayoutAccount> get payoutAccounts => List.unmodifiable(_payoutAccounts);
  List<PayoutBank> get payoutBanks => List.unmodifiable(_payoutBanks);
  List<String> get recentCustomerEmails =>
      List.unmodifiable(_recentCustomerEmails);
  bool get signedIn => _signedIn;
  bool get quoteSent => _quoteSent;
  bool get hasAccount => _profile.hasAccount;
  bool get hasPin => _profile.hasPin;
  bool get isGoogleLinked => (_profile.googleEmail ?? '').trim().isNotEmpty;
  bool get hasDraftProvider => _token != null && !hasAccount;

  void beginAiQuoteEdit({bool applyAdditionalInfo = false}) {
    _regenerateExistingDraft = _draft.publicSlug.isNotEmpty;
    _aiEditMode = applyAdditionalInfo ? 'applyAdditionalInfo' : 'replace';
  }

  Future<void> openQuoteForPreview(QuoteDraft quote) async {
    _draft = quote.copyWith(vatRate: _vatRate);
    _quoteSent = quote.status == 'sent';
    _track('quote_opened:${quote.id}');
    _persistDraft();
    unawaited(_box.put(_sentKey, _quoteSent));
    notifyListeners();
  }

  DashboardSnapshot? get dashboard => _dashboard;

  bool get dashboardLoading => _dashboardLoading;

  String? get dashboardError => _dashboardError;

  String get homeQuoteFilter => _homeQuoteFilter;
  List<QuoteDraft> get homeQuotes => List.unmodifiable(_homeQuotes);
  int get homeQuotesTotal => _homeQuotesTotal;
  bool get homeQuotesLoading => _homeQuotesLoading;
  bool get homeQuotesLoadingMore => _homeQuotesLoadingMore;
  String? get homeQuotesError => _homeQuotesError;
  bool get homeQuotesHasMore => _homeQuotes.length < _homeQuotesTotal;

  EarningsSnapshot? get earnings => _earnings;

  bool get earningsLoading => _earningsLoading;

  String? get earningsError => _earningsError;

  List<QuoteDraft> get templateQuotes => List.unmodifiable(_templateQuotes);
  int get templateQuotesTotal => _templateQuotesTotal;
  String get templateSearch => _templateSearch;
  String? get templateServiceLine => _templateServiceLine;
  List<String> get templateCategories => List.unmodifiable(_templateCategories);
  bool get templateQuotesHasMore =>
      _templateQuotes.length < _templateQuotesTotal;

  bool get templatesLoading => _templatesLoading;
  bool get templatesLoadingMore => _templatesLoadingMore;

  String? get templatesError => _templatesError;

  QuoteDetailResult? get quoteDetail => _quoteDetail;

  bool get quoteDetailLoading => _quoteDetailLoading;

  String? get quoteDetailError => _quoteDetailError;
  bool get hasUnreadNotifications => _unreadNotificationCount > 0;
  int get unreadNotificationCount => _unreadNotificationCount;
  String? get pendingPhone => _pendingPhone;
  String? get activeCompanyId => _activeCompanyId;
  ThemeMode get themeMode => _themeMode;
  double get vatRate => _vatRate;
  CompanyProfile? get activeCompany {
    for (final company in _companies) {
      if (company.id == _activeCompanyId) {
        return company;
      }
    }

    return _companies.isNotEmpty ? _companies.first : null;
  }

  PayoutAccount? get defaultPayoutAccount {
    for (final account in _payoutAccounts) {
      if (account.isDefault) {
        return account;
      }
    }

    return _payoutAccounts.isNotEmpty ? _payoutAccounts.first : null;
  }

  List<String> get events => List.unmodifiable(_events);

  bool get needsBusinessBasics => activeCompany == null
      ? !_profile.hasBusinessBasics
      : !activeCompany!.hasBusinessBasics;
  bool get needsPinSetup => hasAccount && !hasPin && !isGoogleLinked;
  bool get needsPayoutForDraft =>
      _draft.collectDeposit &&
      defaultPayoutAccount == null &&
      !_profile.hasPayoutAccount;
  bool get requiresAccountForDeposit => _draft.collectDeposit && !hasAccount;
  bool get requiresAccountToManageSentQuote => _quoteSent && !hasAccount;

  String get nextAuthRoute =>
      needsBusinessBasics ? '/business-basics' : '/quotes/new';

  String get nextSendRoute {
    if (requiresAccountForDeposit) {
      return accountSetupRoute;
    }

    if (needsPinSetup) {
      return '/account/pin';
    }

    return needsPayoutForDraft ? '/setup/payout' : '/quotes/send';
  }

  String get nextAccountRoute {
    if (needsPinSetup) {
      return '/account/pin';
    }

    if (_draft.id.isEmpty) {
      return '/home';
    }

    if (_draft.collectDeposit) {
      return needsPayoutForDraft ? '/setup/payout' : '/quotes/send';
    }

    return quoteSent ? '/quotes/sent' : '/quotes/send';
  }

  String get startupRoute {
    if (signedIn && hasAccount) {
      return needsPinSetup ? '/account/pin' : '/home';
    }

    if (quoteSent) {
      return hasAccount ? '/home' : '/quotes/sent';
    }

    return signedIn ? nextAuthRoute : '/welcome';
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _track('theme_mode:${mode.name}');
    unawaited(_box.put(_themeModeKey, mode.name));
    notifyListeners();
  }

  void setVatRate(double rate) {
    _vatRate = rate.clamp(0, 1).toDouble();
    _draft = _draft.copyWith(vatRate: _vatRate);
    _track('vat_rate_updated');
    unawaited(_box.put(_vatRateKey, _vatRate));
    _persistDraft();
  }

  Future<void> signIn(String channel) async {
    final session = await _api.createSession(channel: channel);
    await _sessionTokens.setToken(session.token);
    _profile = session.provider.hasBusinessBasics ? session.provider : _profile;
    _signedIn = true;
    _track('sign_in:$channel');
    unawaited(_box.put(_signedInKey, _signedIn));
    await _refreshAccountResources();
    await refreshDashboard();
    unawaited(_maybeSyncPushNotifications());
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    final googleSignIn = _googleSignIn;
    if (googleSignIn == null) {
      throw StateError('GoogleSignInService is not configured.');
    }

    final result = await googleSignIn.signIn();
    final session = await _api.signInWithGoogle(
      idToken: result.idToken,
      token: _token,
    );
    await _sessionTokens.setToken(session.token);
    _profile = session.provider;
    _signedIn = true;
    _pendingPhone = null;
    _track('sign_in:google');
    unawaited(_box.delete(_pendingPhoneKey));
    unawaited(_box.put(_signedInKey, _signedIn));
    await _refreshAccountResources();
    _persistProfile();
    await refreshDashboard();
    unawaited(_maybeSyncPushNotifications());
  }

  Future<void> loginWithPin({
    required String phone,
    required String pin,
  }) async {
    final session = await _api.loginWithPin(
      phone: phone.trim(),
      pin: pin.trim(),
    );
    await _sessionTokens.setToken(session.token);
    _profile = session.provider;
    _signedIn = true;
    _pendingPhone = null;
    _track('login_pin');
    unawaited(_box.delete(_pendingPhoneKey));
    unawaited(_box.put(_signedInKey, _signedIn));
    await _refreshAccountResources();
    _persistProfile();
    await refreshDashboard();
    unawaited(_maybeSyncPushNotifications());
  }

  Future<void> validateStoredSession() async {
    final token = _token;
    if (token == null || token.isEmpty || !_profile.hasAccount) {
      return;
    }

    try {
      final profile = await _api.getProviderProfile(token: token);
      if (!profile.hasAccount) {
        _clearSession();
        return;
      }

      _profile = profile;
      _signedIn = true;
      await _refreshAccountResources();
      _persistProfile();
      unawaited(_box.put(_signedInKey, _signedIn));
      await refreshDashboard();
      unawaited(_maybeSyncPushNotifications());
    } on QuoteProApiException catch (error, stackTrace) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        _clearSession();
        return;
      }
      await _telemetry.captureException(error, stackTrace);
    } catch (error, stackTrace) {
      await _telemetry.captureException(error, stackTrace);
    }
  }

  Future<OtpStartResult> startPhoneOtp(String phone) async {
    _pendingPhone = phone.trim();
    final result = await _api.startPhoneOtp(phone: _pendingPhone!);
    unawaited(_box.put(_pendingPhoneKey, _pendingPhone));
    _track('account_otp_started');
    notifyListeners();
    return result;
  }

  Future<void> verifyPhoneOtp(String code) async {
    final phone = _pendingPhone;
    if (phone == null || phone.isEmpty) {
      throw StateError('No pending phone number to verify.');
    }

    final session = await _api.verifyPhoneOtp(
      phone: phone,
      code: code.trim(),
      token: _token,
    );
    await _sessionTokens.setToken(session.token);
    _profile = _profile.copyWith(
      customerPhone: session.provider.customerPhone.isEmpty
          ? _profile.customerPhone
          : session.provider.customerPhone,
      accountPhone: session.provider.accountPhone ?? phone,
      hasAccount: session.provider.hasAccount,
      hasPin: session.provider.hasPin,
      hasLogo: session.provider.hasLogo,
      hasPayoutAccount:
          session.provider.hasPayoutAccount || _profile.hasPayoutAccount,
      payoutBankName:
          session.provider.payoutBankName ?? _profile.payoutBankName,
      payoutAccountLast4:
          session.provider.payoutAccountLast4 ?? _profile.payoutAccountLast4,
    );
    _signedIn = true;
    _pendingPhone = null;
    _track('account_otp_verified');
    unawaited(_box.delete(_pendingPhoneKey));
    unawaited(_box.put(_signedInKey, _signedIn));
    await _refreshAccountResources();
    _persistProfile();
    await refreshDashboard();
    unawaited(_maybeSyncPushNotifications());
  }

  Future<void> setAccountPin(String pin) async {
    final token = _token;
    if (token == null || !hasAccount) {
      throw StateError('Account required before setting a PIN.');
    }

    final savedProfile = await _api.setAccountPin(
      token: token,
      pin: pin.trim(),
    );
    _profile = _profile.copyWith(
      businessName: savedProfile.businessName.isEmpty
          ? _profile.businessName
          : savedProfile.businessName,
      serviceLine: savedProfile.serviceLine.isEmpty
          ? _profile.serviceLine
          : savedProfile.serviceLine,
      customerPhone: savedProfile.customerPhone.isEmpty
          ? _profile.customerPhone
          : savedProfile.customerPhone,
      accountPhone: savedProfile.accountPhone ?? _profile.accountPhone,
      hasAccount: savedProfile.hasAccount,
      hasPin: savedProfile.hasPin,
      hasLogo: savedProfile.hasLogo,
      hasPayoutAccount:
          savedProfile.hasPayoutAccount || _profile.hasPayoutAccount,
      payoutBankName: savedProfile.payoutBankName ?? _profile.payoutBankName,
      payoutAccountLast4:
          savedProfile.payoutAccountLast4 ?? _profile.payoutAccountLast4,
    );
    _track('account_pin_set');
    await _refreshAccountResources();
    _persistProfile();
    await refreshDashboard();
    unawaited(_maybeSyncPushNotifications());
  }

  Future<void> _maybeSyncPushNotifications() async {
    final bearer = _token;
    if (bearer == null || !_signedIn) {
      await bindPushSession(api: _api, bearerToken: null);
      await unregisterPushToken(_api);
      return;
    }

    final eligible = hasAccount && !needsPinSetup && !needsBusinessBasics;
    if (!eligible) {
      await bindPushSession(api: _api, bearerToken: bearer);
      return;
    }

    await bindPushSession(api: _api, bearerToken: bearer);

    final prompted = _box.get(_notificationPromptDoneKey) == true;
    if (!prompted) {
      await promptPushNotificationsAfterOnboarding(
        api: _api,
        bearerToken: bearer,
      );
      await _box.put(_notificationPromptDoneKey, true);
    } else {
      await refreshPushRegistrationQuiet(api: _api, bearerToken: bearer);
    }
  }

  Future<List<ProviderNotification>> loadNotifications() async {
    final token = _token;
    if (token == null) {
      _setUnreadNotificationCount(0);
      return [];
    }

    final items = await _api.listNotifications(token: token);
    _setUnreadNotificationCount(
      items.where((notification) => notification.isUnread).length,
    );
    return items;
  }

  Future<void> refreshUnreadNotifications() async {
    final token = _token;
    if (token == null) {
      _setUnreadNotificationCount(0);
      return;
    }

    try {
      final items = await _api.listNotifications(token: token, limit: 20);
      _setUnreadNotificationCount(
        items.where((notification) => notification.isUnread).length,
      );
    } catch (e, st) {
      await _telemetry.captureException(e, st);
    }
  }

  Future<void> markNotificationOpened(String notificationId) async {
    final token = _token;
    if (token == null) {
      return;
    }

    await _api.markNotificationRead(
      token: token,
      notificationId: notificationId,
    );
    final nextCount = _unreadNotificationCount - 1;
    _setUnreadNotificationCount(nextCount < 0 ? 0 : nextCount);
  }

  Future<void> deleteNotification(String notificationId) async {
    final token = _token;
    if (token == null) {
      return;
    }

    await _api.deleteNotification(token: token, notificationId: notificationId);
    _track('notification_deleted');
  }

  void _setUnreadNotificationCount(int value) {
    final normalized = value < 0 ? 0 : value;
    if (_unreadNotificationCount == normalized) {
      return;
    }
    _unreadNotificationCount = normalized;
    notifyListeners();
  }

  Future<void> signOut() async {
    await bindPushSession(api: _api, bearerToken: _token);
    await unregisterPushToken(_api);
    if (_googleSignIn != null) {
      try {
        await _googleSignIn.signOut();
      } catch (error, stackTrace) {
        await _telemetry.captureException(error, stackTrace);
      }
    }
    _clearSession();
    _track('sign_out');
  }

  Future<void> saveBusinessBasics({
    required String businessName,
    required String serviceLine,
    String? customerPhone,
  }) async {
    final nextProfile = _profile.copyWith(
      businessName: businessName.trim(),
      serviceLine: serviceLine.trim(),
      customerPhone: customerPhone?.trim() ?? _profile.customerPhone,
    );
    final token = _token;
    _profile = token == null
        ? nextProfile
        : await _api.saveProviderProfile(
            token: token,
            businessName: nextProfile.businessName,
            serviceLine: nextProfile.serviceLine,
            customerPhone: nextProfile.customerPhone,
          );
    if (token == null) {
      _companies = [
        CompanyProfile(
          id: 'local-default-company',
          businessName: nextProfile.businessName,
          serviceLine: nextProfile.serviceLine,
          customerPhone: nextProfile.customerPhone,
          isDefault: true,
        ),
      ];
      _activeCompanyId = _companies.first.id;
      _persistCompanies();
    } else {
      await _refreshCompanies();
    }
    _track('business_basics_saved');
    _persistProfile();
    if (token != null) {
      unawaited(_maybeSyncPushNotifications());
    }
  }

  Future<void> addCompany({
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    final token = _token;
    if (token == null) {
      throw StateError('Sign in required before adding a company.');
    }

    final company = await _api.createCompany(
      token: token,
      businessName: businessName.trim(),
      serviceLine: serviceLine.trim(),
      customerPhone: customerPhone.trim(),
      logoUrl: logoUrl,
    );
    _companies = _upsertCompany(company);
    _activeCompanyId = company.id;
    _track('company_added');
    _persistCompanies();
  }

  Future<void> updateCompany({
    required String companyId,
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    final token = _token;
    if (token == null) {
      throw StateError('Sign in required before updating a company.');
    }

    final company = await _api.updateCompany(
      token: token,
      companyId: companyId,
      businessName: businessName.trim(),
      serviceLine: serviceLine.trim(),
      customerPhone: customerPhone.trim(),
      logoUrl: logoUrl,
    );
    _companies = _upsertCompany(company);
    _track('company_updated');
    _persistCompanies();
  }

  Future<void> uploadCompanyLogo({
    required String companyId,
    required String filePath,
  }) async {
    final token = _token;
    if (token == null) {
      throw StateError('Sign in required before uploading a company logo.');
    }

    final company = await _api.uploadCompanyLogo(
      token: token,
      companyId: companyId,
      filePath: filePath,
    );
    _companies = _upsertCompany(company);
    _track('company_logo_uploaded');
    _persistCompanies();
  }

  void selectCompany(String companyId) {
    if (!_companies.any((company) => company.id == companyId)) {
      throw StateError('Company does not exist.');
    }

    _activeCompanyId = companyId;
    _track('company_selected');
    unawaited(_box.put(_activeCompanyIdKey, _activeCompanyId));
    notifyListeners();
  }

  Future<void> createDraft({
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
  }) async {
    final token = _token;
    final company = activeCompany;
    final trimmedCustomerName = customerName.trim();
    final trimmedCustomerPhone = customerPhone.trim();
    final trimmedCustomerLocation = customerLocation.trim();
    final trimmedPrompt = prompt.trim();

    if (token == null) {
      _draft = _draft.copyWith(
        customerName: trimmedCustomerName,
        customerPhone: trimmedCustomerPhone,
        customerLocation: trimmedCustomerLocation,
        companyId: company?.id ?? '',
        companyName: company?.businessName ?? _profile.businessName,
        companyServiceLine: company?.serviceLine ?? _profile.serviceLine,
        companyLogoUrl: company?.logoUrl,
        prompt: trimmedPrompt,
        jobTitle: 'Full bathroom re-piping',
        vatRate: _vatRate,
        items: seededLineItems(),
      );
    } else if (_regenerateExistingDraft && _draft.publicSlug.isNotEmpty) {
      _draft = await _api.regenerateQuote(
        token: token,
        quoteId: _draft.id,
        customerName: trimmedCustomerName,
        customerPhone: trimmedCustomerPhone,
        customerLocation: trimmedCustomerLocation,
        prompt: trimmedPrompt,
        collectDeposit: _draft.collectDeposit,
        aiEditMode: _aiEditMode,
      );
    } else {
      _draft = await _api.createQuote(
        token: token,
        companyId: company?.id,
        customerName: trimmedCustomerName,
        customerPhone: trimmedCustomerPhone,
        customerLocation: trimmedCustomerLocation,
        prompt: trimmedPrompt,
        collectDeposit: _draft.collectDeposit,
      );
    }
    _regenerateExistingDraft = false;
    _aiEditMode = 'replace';
    _draft = _draft.copyWith(vatRate: _vatRate);
    _track('quote_started');
    _persistDraft();
  }

  Future<void> createManualDraft({
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
  }) async {
    final token = _token;
    final company = activeCompany;
    final trimmedPrompt = prompt.trim();
    final jobTitle = trimmedPrompt.isEmpty
        ? 'Manual service quote'
        : trimmedPrompt;
    const items = <QuoteLineItem>[];

    if (token == null) {
      _draft = QuoteDraft.empty().copyWith(
        customerName: customerName.trim(),
        customerPhone: customerPhone.trim(),
        customerLocation: customerLocation.trim(),
        companyId: company?.id ?? '',
        companyName: company?.businessName ?? _profile.businessName,
        companyServiceLine: company?.serviceLine ?? _profile.serviceLine,
        companyLogoUrl: company?.logoUrl,
        prompt: trimmedPrompt,
        jobTitle: jobTitle,
        vatRate: _vatRate,
        items: items,
      );
    } else {
      _draft = await _api.createQuoteFromTemplate(
        token: token,
        companyId: company?.id,
        customerName: customerName.trim(),
        customerPhone: customerPhone.trim(),
        customerLocation: customerLocation.trim(),
        prompt: trimmedPrompt,
        jobTitle: jobTitle,
        description: trimmedPrompt,
        collectDeposit: _draft.collectDeposit,
        items: items,
      );
      _draft = _draft.copyWith(vatRate: _vatRate);
    }

    _track('quote_started:manual');
    _persistDraft();
    notifyListeners();
  }

  Future<void> seedFromTemplate([QuoteDraft? template]) async {
    if (template != null) {
      _draft = template.copyWith(vatRate: _vatRate);
      _track('quote_opened:template:${template.id}');
      _persistDraft();
      notifyListeners();
      return;
    }

    await createDraft(
      customerName: 'Adunni Okafor',
      customerPhone: '+234 807 512 3391',
      customerLocation: 'Lekki Phase 1, Lagos',
      prompt:
          'Customer needs a full bathroom re-piping job for two sinks, one bathtub and one shower. Replace old copper with PPR. Include labour for two plumbers over three days.',
    );
    _track('quote_started:template');
  }

  Future<void> seedFromLastQuote() async {
    await createDraft(
      customerName: 'Adunni Okafor',
      customerPhone: '+234 807 512 3391',
      customerLocation: 'Lekki Phase 1, Lagos',
      prompt:
          'Duplicate the last bathroom re-piping quote for Adunni and update it for the same scope starting next Monday.',
    );
    _track('quote_started:last_quote');
  }

  Future<void> seedFromVoicePrompt() async {
    await createDraft(
      customerName: 'Adunni Okafor',
      customerPhone: '+234 807 512 3391',
      customerLocation: 'Lekki Phase 1, Lagos',
      prompt:
          'Voice note: full bathroom re-piping with PPR for two sinks, one bathtub and one shower. Include materials, removal of old copper and two plumbers for three days.',
    );
    _track('quote_started:voice');
  }

  Future<void> setCollectDeposit(bool value) async {
    _draft = _draft.copyWith(collectDeposit: value);
    final token = _token;
    if (token != null && _draft.id.isNotEmpty) {
      final updatedDraft = await _api.updateQuoteDeposit(
        token: token,
        quoteId: _draft.id,
        collectDeposit: value,
      );
      _draft = updatedDraft.items.isEmpty
          ? _draft.copyWith(collectDeposit: value)
          : updatedDraft.copyWith(vatRate: _vatRate);
    }
    _track(value ? 'collect_deposit_enabled' : 'collect_deposit_disabled');
    _persistDraft();
  }

  Future<void> updateDraftLineItem(QuoteLineItem item) async {
    final items = [
      for (final existing in _draft.items)
        if (existing.id == item.id) item else existing,
    ];
    await _saveDraftItems(items);
    _track('quote_line_updated');
  }

  Future<void> addDraftLineItem(QuoteLineItem item) async {
    await _saveDraftItems([..._draft.items, item]);
    _track('quote_line_added');
  }

  Future<void> removeDraftLineItem(String itemId) async {
    final items = _draft.items.where((item) => item.id != itemId).toList();
    if (items.isEmpty) {
      throw StateError('A quote must have at least one line item.');
    }
    await _saveDraftItems(items);
    _track('quote_line_removed');
  }

  Future<void> _saveDraftItems(List<QuoteLineItem> items) async {
    final nextDraft = _draft.copyWith(items: items);
    final token = _token;
    if (token == null || nextDraft.id.isEmpty) {
      _draft = nextDraft;
    } else {
      _draft = await _api.updateQuoteContent(
        token: token,
        quoteId: nextDraft.id,
        jobTitle: nextDraft.jobTitle.isEmpty
            ? 'Custom service job'
            : nextDraft.jobTitle,
        description: nextDraft.prompt.isEmpty
            ? nextDraft.jobTitle
            : nextDraft.prompt,
        items: items,
      );
    }
    _persistDraft();
    notifyListeners();
  }

  Future<void> savePayout({
    required String bankName,
    required String bankCode,
    required String accountNumber,
  }) async {
    final trimmedBankName = bankName.trim();
    final trimmedBankCode = bankCode.trim();
    final trimmedAccountNumber = accountNumber.trim();
    if (trimmedBankName.isEmpty || trimmedBankCode.isEmpty) {
      throw ArgumentError('Bank is required before saving payout.');
    }
    if (!RegExp(r'^\d{10}$').hasMatch(trimmedAccountNumber)) {
      throw ArgumentError('Account number must be 10 digits.');
    }
    final accountLast4 = trimmedAccountNumber.substring(
      trimmedAccountNumber.length - 4,
    );
    final nextProfile = _profile.copyWith(
      hasPayoutAccount: true,
      payoutBankName: trimmedBankName,
      payoutAccountLast4: accountLast4,
    );
    final token = _token;
    if (token == null) {
      _profile = nextProfile;
    } else if (!hasAccount) {
      throw StateError('Account required before saving payout.');
    } else {
      final created = await _api.createPayoutAccount(
        token: token,
        bankName: trimmedBankName,
        bankCode: trimmedBankCode,
        accountNumber: trimmedAccountNumber,
      );
      final payout = created.isDefault
          ? created
          : await _api.setDefaultPayoutAccount(
              token: token,
              payoutAccountId: created.id,
            );
      _profile = nextProfile.copyWith(
        hasPayoutAccount: true,
        payoutBankName: payout.bankName,
        payoutAccountLast4: payout.accountLast4,
      );
      await _refreshPayoutAccounts();
    }
    _track('payout_connected');
    _persistProfile();
  }

  Future<List<PayoutBank>> loadPayoutBanks({bool force = false}) async {
    if (_payoutBanks.isNotEmpty && !force) {
      return _payoutBanks;
    }

    final token = _token;
    if (token == null || token.isEmpty) {
      return const [];
    }

    final banks = await _api.listPayoutBanks(token: token);
    _payoutBanks = banks;
    notifyListeners();
    return banks;
  }

  Future<PayoutAccountResolution> resolvePayoutAccount({
    required String bankCode,
    required String accountNumber,
  }) async {
    final token = _token;
    if (token == null || !hasAccount) {
      throw StateError('Account required before resolving payout account.');
    }

    return _api.resolvePayoutAccount(
      token: token,
      bankCode: bankCode.trim(),
      accountNumber: accountNumber.trim(),
    );
  }

  Future<void> setDefaultPayout(String payoutAccountId) async {
    final token = _token;
    if (token == null || !hasAccount) {
      throw StateError('Account required before changing payout default.');
    }

    final updated = await _api.setDefaultPayoutAccount(
      token: token,
      payoutAccountId: payoutAccountId,
    );
    _payoutAccounts = [
      for (final account in _payoutAccounts)
        account.copyWith(isDefault: account.id == updated.id),
    ];
    if (!_payoutAccounts.any((account) => account.id == updated.id)) {
      _payoutAccounts = [updated, ..._payoutAccounts];
    }
    _profile = _profile.copyWith(
      hasPayoutAccount: true,
      payoutBankName: updated.bankName,
      payoutAccountLast4: updated.accountLast4,
    );
    _track('payout_default_changed');
    _persistPayoutAccounts();
    _persistProfile();
  }

  Future<void> markQuoteSent({
    String channel = 'link',
    String? destination,
  }) async {
    final token = _token;
    if (token != null && _draft.id.isNotEmpty) {
      await _api.sendQuote(
        token: token,
        quoteId: _draft.id,
        channel: channel,
        destination: destination,
      );
    }
    _quoteSent = true;
    _draft = _draft.copyWith(status: 'sent');
    if (channel == 'email' && destination != null) {
      _rememberCustomerEmail(destination);
    }
    _track('quote_sent');
    unawaited(_box.put(_sentKey, _quoteSent));
    _persistDraft();
    await refreshDashboard();
  }

  Future<void> ensureEditableDraft() async {
    if (_draft.status == 'draft' || _draft.id.isEmpty) {
      return;
    }

    final t = _token;
    if (t == null || _draft.id.isEmpty) {
      _draft = _draft.copyWith(status: 'draft');
      _persistDraft();
      notifyListeners();
      return;
    }

    _draft = await _api.getOrCreateQuoteEditDraft(token: t, quoteId: _draft.id);
    _draft = _draft.copyWith(vatRate: _vatRate);
    _quoteSent = false;
    _track('quote_edit_draft_opened');
    _persistDraft();
    unawaited(_box.put(_sentKey, _quoteSent));
    notifyListeners();
  }

  Future<void> applyAdditionalInfoToDraft(String additionalInfo) async {
    final trimmed = additionalInfo.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Additional information is required.');
    }

    final token = _token;
    if (token == null || _draft.id.isEmpty) {
      final separator = _draft.prompt.trim().isEmpty ? '' : '\n\n';
      _draft = _draft.copyWith(prompt: '${_draft.prompt}$separator$trimmed');
    } else {
      _draft = await _api.regenerateQuote(
        token: token,
        quoteId: _draft.id,
        customerName: _draft.customerName,
        customerPhone: _draft.customerPhone,
        customerLocation: _draft.customerLocation,
        prompt: trimmed,
        collectDeposit: _draft.collectDeposit,
        aiEditMode: 'applyAdditionalInfo',
      );
      _draft = _draft.copyWith(vatRate: _vatRate);
    }

    _track('quote_ai_additional_info_applied');
    _persistDraft();
    notifyListeners();
  }

  Future<void> archiveQuote(String quoteId) async {
    final t = _token;
    if (t == null || quoteId.isEmpty) {
      return;
    }

    await _api.archiveQuote(token: t, quoteId: quoteId);
    _track('quote_archived');
    if (_matchesDraftRef(quoteId)) {
      _draft = QuoteDraft.empty();
      _quoteSent = false;
      _persistDraft();
      unawaited(_box.put(_sentKey, _quoteSent));
    }
    await refreshDashboard();
    await refreshTemplates();
  }

  Future<void> deleteQuote(String quoteId) async {
    final t = _token;
    if (t == null || quoteId.isEmpty) {
      return;
    }

    await _api.deleteQuote(token: t, quoteId: quoteId);
    _track('quote_deleted');
    if (_matchesDraftRef(quoteId)) {
      _draft = QuoteDraft.empty();
      _quoteSent = false;
      _persistDraft();
      unawaited(_box.put(_sentKey, _quoteSent));
    }
    await refreshDashboard();
    await refreshTemplates();
  }

  bool _matchesDraftRef(String quoteId) {
    return _draft.id == quoteId || _draft.publicSlug == quoteId;
  }

  void resetQuoteFlow() {
    _draft = QuoteDraft.empty();
    _quoteSent = false;
    _track('quote_reset');
    unawaited(_box.put(_sentKey, _quoteSent));
    _persistDraft();
  }

  Future<void> refreshDashboard() async {
    final t = _token;
    if (t == null) {
      return;
    }
    _dashboardLoading = true;
    _dashboardError = null;
    notifyListeners();
    try {
      _dashboard = await _api.fetchDashboard(token: t);
      await refreshHomeQuotes();
      unawaited(refreshUnreadNotifications());
    } catch (e, st) {
      _dashboardError = 'Could not load dashboard';
      await _telemetry.captureException(e, st);
    } finally {
      _dashboardLoading = false;
      notifyListeners();
    }
  }

  Future<void> setHomeQuoteFilter(String filter) async {
    if (_homeQuoteFilter == filter) {
      return;
    }

    _homeQuoteFilter = filter;
    await refreshHomeQuotes();
  }

  Future<void> refreshHomeQuotes() async {
    final t = _token;
    if (t == null) {
      return;
    }

    _homeQuotesLoading = true;
    _homeQuotesError = null;
    notifyListeners();
    try {
      final page = await _api.listQuotePage(
        token: t,
        filter: _homeQuoteFilter,
        limit: _homeQuotePageSize,
        offset: 0,
        search: null,
        serviceLine: null,
      );
      _homeQuotes = page.quotes;
      _homeQuotesTotal = page.total;
    } catch (e, st) {
      _homeQuotesError = 'Could not load quotes';
      await _telemetry.captureException(e, st);
    } finally {
      _homeQuotesLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreHomeQuotes() async {
    final t = _token;
    if (t == null || _homeQuotesLoadingMore || !homeQuotesHasMore) {
      return;
    }

    _homeQuotesLoadingMore = true;
    _homeQuotesError = null;
    notifyListeners();
    try {
      final page = await _api.listQuotePage(
        token: t,
        filter: _homeQuoteFilter,
        limit: _homeQuotePageSize,
        offset: _homeQuotes.length,
        search: null,
        serviceLine: null,
      );
      _homeQuotes = [..._homeQuotes, ...page.quotes];
      _homeQuotesTotal = page.total;
    } catch (e, st) {
      _homeQuotesError = 'Could not load more quotes';
      await _telemetry.captureException(e, st);
    } finally {
      _homeQuotesLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refreshEarnings() async {
    final t = _token;
    if (t == null) {
      return;
    }
    _earningsLoading = true;
    _earningsError = null;
    notifyListeners();
    try {
      _earnings = await _api.fetchEarnings(token: t);
    } catch (e, st) {
      _earningsError = 'Could not load earnings';
      await _telemetry.captureException(e, st);
    } finally {
      _earningsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshTemplates() async {
    final t = _token;
    if (t == null) {
      return;
    }
    _templatesLoading = true;
    _templatesError = null;
    notifyListeners();
    try {
      final page = await _api.listQuotePage(
        token: t,
        filter: 'all',
        limit: _templateQuotePageSize,
        offset: 0,
        search: _templateSearch,
        serviceLine: _templateServiceLine,
      );
      _templateQuotes = page.quotes;
      _templateQuotesTotal = page.total;
      _templateCategories = page.categories;
    } catch (e, st) {
      _templatesError = 'Could not load quote templates';
      await _telemetry.captureException(e, st);
    } finally {
      _templatesLoading = false;
      notifyListeners();
    }
  }

  Future<void> setTemplateSearch(String search) async {
    final trimmed = search.trim();
    if (_templateSearch == trimmed) {
      return;
    }

    _templateSearch = trimmed;
    await refreshTemplates();
  }

  Future<void> setTemplateServiceLine(String? serviceLine) async {
    final normalized = serviceLine?.trim();
    final next = normalized == null || normalized.isEmpty ? null : normalized;
    if (_templateServiceLine == next) {
      return;
    }

    _templateServiceLine = next;
    await refreshTemplates();
  }

  Future<void> loadMoreTemplates() async {
    final t = _token;
    if (t == null || _templatesLoadingMore || !templateQuotesHasMore) {
      return;
    }

    _templatesLoadingMore = true;
    _templatesError = null;
    notifyListeners();
    try {
      final page = await _api.listQuotePage(
        token: t,
        filter: 'all',
        limit: _templateQuotePageSize,
        offset: _templateQuotes.length,
        search: _templateSearch,
        serviceLine: _templateServiceLine,
      );
      _templateQuotes = [..._templateQuotes, ...page.quotes];
      _templateQuotesTotal = page.total;
      _templateCategories = page.categories;
    } catch (e, st) {
      _templatesError = 'Could not load more quote templates';
      await _telemetry.captureException(e, st);
    } finally {
      _templatesLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadQuoteDetail(String quoteId) async {
    final t = _token;
    if (t == null || quoteId.isEmpty) {
      _quoteDetail = null;
      _quoteDetailError = null;
      notifyListeners();
      return;
    }
    _quoteDetailLoading = true;
    _quoteDetailError = null;
    _quoteDetail = null;
    notifyListeners();
    try {
      _quoteDetail = await _api.fetchQuoteDetail(token: t, quoteId: quoteId);
    } catch (e, st) {
      _quoteDetailError = 'Could not load quote';
      await _telemetry.captureException(e, st);
    } finally {
      _quoteDetailLoading = false;
      notifyListeners();
    }
  }

  void _restore() {
    final storedProfile = _box.get(_profileKey);
    if (storedProfile is Map) {
      _profile = ProviderProfile.fromJson(
        Map<String, dynamic>.from(storedProfile),
      );
    }

    final storedDraft = _box.get(_draftKey);
    if (storedDraft is Map) {
      _draft = QuoteDraft.fromJson(_draftFromStorageJson(storedDraft));
    }

    final storedVatRate = _box.get(_vatRateKey);
    if (storedVatRate is num) {
      _vatRate = storedVatRate.toDouble().clamp(0, 1).toDouble();
      _draft = _draft.copyWith(vatRate: _vatRate);
    }

    final storedThemeMode = _box.get(_themeModeKey);
    if (storedThemeMode is String) {
      _themeMode = switch (storedThemeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    }

    final storedSignedIn = _box.get(_signedInKey);
    if (storedSignedIn is bool) {
      _signedIn = storedSignedIn;
    }

    final storedPendingPhone = _box.get(_pendingPhoneKey);
    if (storedPendingPhone is String && storedPendingPhone.isNotEmpty) {
      _pendingPhone = storedPendingPhone;
    }

    final storedCompanies = _box.get(_companiesKey);
    if (storedCompanies is List) {
      _companies = [
        for (final company in storedCompanies)
          if (company is Map)
            CompanyProfile.fromJson(Map<String, dynamic>.from(company)),
      ];
    }

    final storedActiveCompanyId = _box.get(_activeCompanyIdKey);
    if (storedActiveCompanyId is String && storedActiveCompanyId.isNotEmpty) {
      _activeCompanyId = storedActiveCompanyId;
    }

    final storedPayoutAccounts = _box.get(_payoutAccountsKey);
    if (storedPayoutAccounts is List) {
      _payoutAccounts = [
        for (final account in storedPayoutAccounts)
          if (account is Map)
            PayoutAccount.fromJson(Map<String, dynamic>.from(account)),
      ];
    }

    final storedRecentEmails = _box.get(_recentCustomerEmailsKey);
    if (storedRecentEmails is List) {
      _recentCustomerEmails = [
        for (final email in storedRecentEmails)
          if (email is String && email.trim().isNotEmpty) email.trim(),
      ];
    }

    final storedSent = _box.get(_sentKey);
    if (storedSent is bool) {
      _quoteSent = storedSent;
    }

    final storedEvents = _box.get(_eventsKey);
    if (storedEvents is List) {
      _events.addAll(storedEvents.whereType<String>());
    }
  }

  void _persistProfile() {
    unawaited(_box.put(_profileKey, _profile.toJson()));
    notifyListeners();
  }

  List<CompanyProfile> _upsertCompany(CompanyProfile company) {
    final companies = [
      for (final item in _companies)
        if (item.id == company.id) company else item,
      if (!_companies.any((item) => item.id == company.id)) company,
    ];

    if (_activeCompanyId == company.id) {
      _draft = _draft.copyWith(
        companyId: company.id,
        companyName: company.businessName,
        companyServiceLine: company.serviceLine,
        companyLogoUrl: company.logoUrl,
      );
      _persistDraft();
    }

    return companies;
  }

  Future<void> _refreshAccountResources() async {
    await Future.wait([_refreshCompanies(), _refreshPayoutAccounts()]);
  }

  Future<void> _refreshCompanies() async {
    final token = _token;
    if (token == null) {
      return;
    }

    final companies = await _api.listCompanies(token: token);
    _companies = companies;
    if (_companies.isEmpty) {
      _activeCompanyId = null;
    } else if (_activeCompanyId == null ||
        !_companies.any((company) => company.id == _activeCompanyId)) {
      _activeCompanyId = _companies
          .firstWhere(
            (company) => company.isDefault,
            orElse: () => _companies.first,
          )
          .id;
    }
    _persistCompanies();
  }

  Future<void> _refreshPayoutAccounts() async {
    final token = _token;
    if (token == null || !hasAccount) {
      return;
    }

    _payoutAccounts = await _api.listPayoutAccounts(token: token);
    final defaultAccount = defaultPayoutAccount;
    if (defaultAccount != null) {
      _profile = _profile.copyWith(
        hasPayoutAccount: true,
        payoutBankName: defaultAccount.bankName,
        payoutAccountLast4: defaultAccount.accountLast4,
      );
    }
    _persistPayoutAccounts();
  }

  void _persistCompanies() {
    unawaited(
      _box.put(
        _companiesKey,
        _companies.map((company) => company.toJson()).toList(),
      ),
    );
    if (_activeCompanyId == null) {
      unawaited(_box.delete(_activeCompanyIdKey));
    } else {
      unawaited(_box.put(_activeCompanyIdKey, _activeCompanyId));
    }
    notifyListeners();
  }

  void _persistPayoutAccounts() {
    unawaited(
      _box.put(
        _payoutAccountsKey,
        _payoutAccounts.map((account) => account.toJson()).toList(),
      ),
    );
    notifyListeners();
  }

  void _clearSession() {
    _signedIn = false;
    unawaited(_sessionTokens.setToken(null));
    _dashboard = null;
    _dashboardError = null;
    _homeQuoteFilter = 'all';
    _homeQuotes = const [];
    _homeQuotesTotal = 0;
    _homeQuotesError = null;
    _earnings = null;
    _earningsError = null;
    _templateQuotes = const [];
    _templateQuotesTotal = 0;
    _templateSearch = '';
    _templateServiceLine = null;
    _templateCategories = const [];
    _templatesError = null;
    _quoteDetail = null;
    _quoteDetailError = null;
    _pendingPhone = null;
    _activeCompanyId = null;
    _companies = const [];
    _payoutAccounts = const [];
    _payoutBanks = const [];
    _recentCustomerEmails = const [];
    _profile = const ProviderProfile();
    unawaited(_box.delete(_pendingPhoneKey));
    unawaited(_box.delete(_profileKey));
    unawaited(_box.delete(_companiesKey));
    unawaited(_box.delete(_activeCompanyIdKey));
    unawaited(_box.delete(_payoutAccountsKey));
    unawaited(_box.delete(_recentCustomerEmailsKey));
    unawaited(_box.delete(_notificationPromptDoneKey));
    unawaited(_box.put(_signedInKey, _signedIn));
    notifyListeners();
  }

  void _persistDraft() {
    unawaited(_box.put(_draftKey, _draftToStorageJson(_draft)));
    notifyListeners();
  }

  void _track(String event) {
    _events.add(event);
    unawaited(_box.put(_eventsKey, _events));
    unawaited(_telemetry.track(event));
  }

  void _rememberCustomerEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) {
      return;
    }

    _recentCustomerEmails = [
      email,
      for (final existing in _recentCustomerEmails)
        if (existing.toLowerCase() != email.toLowerCase()) existing,
    ].take(8).toList();
    unawaited(_box.put(_recentCustomerEmailsKey, _recentCustomerEmails));
  }

  Map<String, dynamic> _draftToStorageJson(QuoteDraft draft) {
    final json = draft.toJson();
    json['items'] = draft.items.map((item) => item.toJson()).toList();
    return json;
  }

  Map<String, dynamic> _draftFromStorageJson(
    Map<dynamic, dynamic> storedDraft,
  ) {
    final json = Map<String, dynamic>.from(storedDraft);
    final items = json['items'];

    if (items is List) {
      json['items'] = [
        for (final item in items)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    }

    return json;
  }
}
