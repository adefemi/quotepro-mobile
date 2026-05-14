import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../config/app_env.dart';
import '../models/company_profile.dart';
import '../models/dashboard_data.dart';
import '../models/payout_account.dart';
import '../models/payout_account_resolution.dart';
import '../models/payout_bank.dart';
import '../models/provider_notification.dart';
import '../models/provider_profile.dart';
import '../models/quote_draft.dart';

/// HTTPS API used when compiling a release build without `QUOTEPRO_API_URL`.
const String _kProductionQuoteProApiBaseUrl = 'https://api.quotepro.cloud';

class ApiSession {
  const ApiSession({required this.token, required this.provider});

  final String token;
  final ProviderProfile provider;
}

class OtpStartResult {
  const OtpStartResult({
    required this.phone,
    required this.expiresAt,
    required this.channel,
    required this.delivered,
    this.code,
  });

  final String phone;
  final String expiresAt;
  final String channel;
  final bool delivered;

  /// Only populated when the backend exposes the code (development mode).
  final String? code;
}

abstract class QuoteProApiClient {
  Future<ApiSession> createSession({required String channel});

  Future<ApiSession> signInWithGoogle({required String idToken, String? token});

  Future<ProviderProfile> getProviderProfile({required String token});

  Future<OtpStartResult> startPhoneOtp({required String phone});

  Future<ApiSession> verifyPhoneOtp({
    required String phone,
    required String code,
    String? token,
  });

  Future<ApiSession> loginWithPin({required String phone, required String pin});

  Future<ProviderProfile> setAccountPin({
    required String token,
    required String pin,
  });

  Future<List<CompanyProfile>> listCompanies({required String token});

  Future<CompanyProfile> createCompany({
    required String token,
    required String businessName,
    required String serviceLine,
    String customerPhone,
    String? logoUrl,
  });

  Future<CompanyProfile> updateCompany({
    required String token,
    required String companyId,
    required String businessName,
    required String serviceLine,
    String customerPhone,
    String? logoUrl,
  });

  Future<CompanyProfile> uploadCompanyLogo({
    required String token,
    required String companyId,
    required String filePath,
  });

  Future<ProviderProfile> saveProviderProfile({
    required String token,
    required String businessName,
    required String serviceLine,
    required String customerPhone,
  });

  Future<ProviderProfile> savePayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  });

  Future<List<PayoutBank>> listPayoutBanks({required String token});

  Future<PayoutAccountResolution> resolvePayoutAccount({
    required String token,
    required String bankCode,
    required String accountNumber,
  });

  Future<List<PayoutAccount>> listPayoutAccounts({required String token});

  Future<PayoutAccount> createPayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  });

  Future<PayoutAccount> setDefaultPayoutAccount({
    required String token,
    required String payoutAccountId,
  });

  Future<QuoteDraft> createQuote({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
  });

  Future<QuoteDraft> createQuoteFromTemplate({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required String jobTitle,
    required String description,
    required bool collectDeposit,
    required List<QuoteLineItem> items,
  });

  Future<QuoteDraft> getOrCreateQuoteEditDraft({
    required String token,
    required String quoteId,
  });

  Future<QuoteDraft> updateQuoteDeposit({
    required String token,
    required String quoteId,
    required bool collectDeposit,
  });

  Future<QuoteDraft> updateQuoteContent({
    required String token,
    required String quoteId,
    required String jobTitle,
    required String description,
    required List<QuoteLineItem> items,
  });

  Future<QuoteDraft> regenerateQuote({
    required String token,
    required String quoteId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
    String aiEditMode = 'replace',
  });

  Future<void> sendQuote({
    required String token,
    required String quoteId,
    required String channel,
    String? destination,
  });

  Future<void> archiveQuote({required String token, required String quoteId});

  Future<void> deleteQuote({required String token, required String quoteId});

  Future<List<QuoteDraft>> listQuotes({required String token});

  Future<QuoteListPage> listQuotePage({
    required String token,
    required String filter,
    required int limit,
    required int offset,
    String? search,
    String? serviceLine,
  });

  Future<DashboardSnapshot> fetchDashboard({required String token});

  Future<EarningsSnapshot> fetchEarnings({required String token});

  Future<QuoteDetailResult> fetchQuoteDetail({
    required String token,
    required String quoteId,
  });

  Future<void> upsertPushToken({
    required String token,
    required String fcmToken,
    required String platform,
    String? appVersion,
    String? deviceId,
  });

  Future<void> deletePushToken({
    required String token,
    required String fcmToken,
  });

  Future<List<ProviderNotification>> listNotifications({
    required String token,
    int limit = 50,
  });

  Future<void> markNotificationRead({
    required String token,
    required String notificationId,
  });

  Future<void> deleteNotification({
    required String token,
    required String notificationId,
  });
}

class HttpQuoteProApiClient implements QuoteProApiClient {
  HttpQuoteProApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.requestTimeout = const Duration(seconds: 60),
  }) : _httpClient = httpClient ?? http.Client();

  factory HttpQuoteProApiClient.fromEnvironment() {
    final configuredBaseUrl = AppEnv.apiUrl;
    if (configuredBaseUrl.isNotEmpty) {
      return HttpQuoteProApiClient(baseUrl: configuredBaseUrl);
    }
    const isRelease = bool.fromEnvironment('dart.vm.product');
    if (isRelease) {
      return HttpQuoteProApiClient(baseUrl: _kProductionQuoteProApiBaseUrl);
    }
    return HttpQuoteProApiClient(
      baseUrl: Platform.isAndroid
          ? 'http://10.0.2.2:4000'
          : 'http://localhost:4000',
    );
  }

  final String baseUrl;
  final http.Client _httpClient;
  final Duration requestTimeout;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers([String? token]) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _json(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final request = http.Request(method, _uri(path));
    request.headers.addAll(_headers(token));
    if (body != null) {
      request.body = jsonEncode(body);
    }

    final streamed = await _httpClient.send(request).timeout(requestTimeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw QuoteProApiException(response.statusCode, response.body);
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> _empty(String method, String path, {String? token}) async {
    final request = http.Request(method, _uri(path));
    request.headers.addAll(_headers(token));

    final streamed = await _httpClient.send(request).timeout(requestTimeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw QuoteProApiException(response.statusCode, response.body);
    }
  }

  @override
  Future<ApiSession> createSession({required String channel}) async {
    final json = await _json(
      'POST',
      '/auth/session',
      body: {'channel': channel},
    );
    return ApiSession(
      token: json['token'] as String,
      provider: _profileFromJson(json['provider'] as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiSession> signInWithGoogle({
    required String idToken,
    String? token,
  }) async {
    final json = await _json(
      'POST',
      '/auth/google',
      token: token,
      body: {'idToken': idToken},
    );
    return ApiSession(
      token: json['token'] as String,
      provider: _profileFromJson(json['provider'] as Map<String, dynamic>),
    );
  }

  @override
  Future<ProviderProfile> getProviderProfile({required String token}) async {
    final json = await _json('GET', '/providers/me', token: token);
    return _profileFromJson(json);
  }

  @override
  Future<OtpStartResult> startPhoneOtp({required String phone}) async {
    final json = await _json('POST', '/auth/otp/start', body: {'phone': phone});
    return OtpStartResult(
      phone: (json['phone'] as String?) ?? phone,
      expiresAt: (json['expiresAt'] as String?) ?? '',
      channel: (json['channel'] as String?) ?? 'whatsapp',
      delivered: (json['delivered'] as bool?) ?? false,
      code: json['code'] as String?,
    );
  }

  @override
  Future<ApiSession> verifyPhoneOtp({
    required String phone,
    required String code,
    String? token,
  }) async {
    final json = await _json(
      'POST',
      '/auth/otp/verify',
      token: token,
      body: {'phone': phone, 'code': code},
    );
    return ApiSession(
      token: json['token'] as String,
      provider: _profileFromJson(json['provider'] as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiSession> loginWithPin({
    required String phone,
    required String pin,
  }) async {
    final json = await _json(
      'POST',
      '/auth/login/pin',
      body: {'phone': phone, 'pin': pin},
    );
    return ApiSession(
      token: json['token'] as String,
      provider: _profileFromJson(json['provider'] as Map<String, dynamic>),
    );
  }

  @override
  Future<ProviderProfile> setAccountPin({
    required String token,
    required String pin,
  }) async {
    final json = await _json(
      'PUT',
      '/providers/me/pin',
      token: token,
      body: {'pin': pin},
    );
    return _profileFromJson(json);
  }

  @override
  Future<List<CompanyProfile>> listCompanies({required String token}) async {
    final json = await _json('GET', '/companies', token: token);
    return [
      for (final company in (json['companies'] as List<dynamic>? ?? const []))
        _companyFromJson(company as Map<String, dynamic>),
    ];
  }

  @override
  Future<CompanyProfile> createCompany({
    required String token,
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    final body = <String, dynamic>{
      'businessName': businessName,
      'serviceLine': serviceLine,
      'customerPhone': customerPhone,
    };
    if (logoUrl != null) {
      body['logoUrl'] = logoUrl;
    }

    final json = await _json('POST', '/companies', token: token, body: body);
    return _companyFromJson(json);
  }

  @override
  Future<CompanyProfile> updateCompany({
    required String token,
    required String companyId,
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    final body = <String, dynamic>{
      'businessName': businessName,
      'serviceLine': serviceLine,
      'customerPhone': customerPhone,
    };
    if (logoUrl != null) {
      body['logoUrl'] = logoUrl;
    }

    final json = await _json(
      'PUT',
      '/companies/$companyId',
      token: token,
      body: body,
    );
    return _companyFromJson(json);
  }

  @override
  Future<CompanyProfile> uploadCompanyLogo({
    required String token,
    required String companyId,
    required String filePath,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _uri('/companies/$companyId/logo'),
    );
    request.headers.addAll({'Authorization': 'Bearer $token'});
    request.files.add(
      await http.MultipartFile.fromPath(
        'logo',
        filePath,
        contentType: _logoContentType(filePath),
      ),
    );

    final streamed = await _httpClient.send(request).timeout(requestTimeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw QuoteProApiException(response.statusCode, response.body);
    }

    return _companyFromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<ProviderProfile> saveProviderProfile({
    required String token,
    required String businessName,
    required String serviceLine,
    required String customerPhone,
  }) async {
    final json = await _json(
      'PUT',
      '/providers/me',
      token: token,
      body: {
        'businessName': businessName,
        'serviceLine': serviceLine,
        'customerPhone': customerPhone,
      },
    );
    return _profileFromJson(json);
  }

  @override
  Future<ProviderProfile> savePayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  }) async {
    final json = await _json(
      'PUT',
      '/providers/me/payout',
      token: token,
      body: {
        'bankName': bankName,
        'bankCode': bankCode,
        'accountNumber': accountNumber,
      },
    );
    return _profileFromJson(json);
  }

  @override
  Future<List<PayoutBank>> listPayoutBanks({required String token}) async {
    final json = await _json('GET', '/payout-banks', token: token);
    return [
      for (final bank in (json['banks'] as List<dynamic>? ?? const []))
        PayoutBank.fromJson(bank as Map<String, dynamic>),
    ];
  }

  @override
  Future<PayoutAccountResolution> resolvePayoutAccount({
    required String token,
    required String bankCode,
    required String accountNumber,
  }) async {
    final json = await _json(
      'POST',
      '/payout-accounts/resolve',
      token: token,
      body: {'bankCode': bankCode, 'accountNumber': accountNumber},
    );
    return PayoutAccountResolution.fromJson(json);
  }

  @override
  Future<List<PayoutAccount>> listPayoutAccounts({
    required String token,
  }) async {
    final json = await _json('GET', '/payout-accounts', token: token);
    return [
      for (final account
          in (json['payoutAccounts'] as List<dynamic>? ?? const []))
        _payoutAccountFromJson(account as Map<String, dynamic>),
    ];
  }

  @override
  Future<PayoutAccount> createPayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  }) async {
    final json = await _json(
      'POST',
      '/payout-accounts',
      token: token,
      body: {
        'bankName': bankName,
        'bankCode': bankCode,
        'accountNumber': accountNumber,
      },
    );
    return _payoutAccountFromJson(json);
  }

  @override
  Future<PayoutAccount> setDefaultPayoutAccount({
    required String token,
    required String payoutAccountId,
  }) async {
    final json = await _json(
      'POST',
      '/payout-accounts/$payoutAccountId/default',
      token: token,
    );
    return _payoutAccountFromJson(json);
  }

  @override
  Future<QuoteDraft> createQuote({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
  }) async {
    final body = <String, dynamic>{
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerLocation': customerLocation,
      'prompt': prompt,
      'collectDeposit': collectDeposit,
    };
    if (companyId != null) {
      body['companyId'] = companyId;
    }

    final json = await _json('POST', '/quotes', token: token, body: body);
    return _quoteFromJson(json);
  }

  @override
  Future<QuoteDraft> createQuoteFromTemplate({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required String jobTitle,
    required String description,
    required bool collectDeposit,
    required List<QuoteLineItem> items,
  }) async {
    final body = <String, dynamic>{
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerLocation': customerLocation,
      'prompt': prompt,
      'jobTitle': jobTitle,
      'description': description,
      'collectDeposit': collectDeposit,
      'items': [
        for (final item in items)
          {
            'title': item.title,
            'quantityLabel': item.quantityLabel,
            'unitAmount': item.unitAmount,
            'totalAmount': item.totalAmount,
          },
      ],
    };
    if (companyId != null) {
      body['companyId'] = companyId;
    }

    final json = await _json('POST', '/quotes', token: token, body: body);
    return _quoteFromJson(json);
  }

  @override
  Future<QuoteDraft> getOrCreateQuoteEditDraft({
    required String token,
    required String quoteId,
  }) async {
    final json = await _json(
      'POST',
      '/quotes/$quoteId/edit-draft',
      token: token,
    );
    return _quoteFromJson(json);
  }

  @override
  Future<QuoteDraft> updateQuoteDeposit({
    required String token,
    required String quoteId,
    required bool collectDeposit,
  }) async {
    final json = await _json(
      'PATCH',
      '/quotes/$quoteId',
      token: token,
      body: {'collectDeposit': collectDeposit},
    );
    return _quoteFromJson(json);
  }

  @override
  Future<QuoteDraft> updateQuoteContent({
    required String token,
    required String quoteId,
    required String jobTitle,
    required String description,
    required List<QuoteLineItem> items,
  }) async {
    final json = await _json(
      'PATCH',
      '/quotes/$quoteId',
      token: token,
      body: {
        'jobTitle': jobTitle,
        'description': description,
        'items': [
          for (final item in items)
            {
              'title': item.title,
              'quantityLabel': item.quantityLabel,
              'unitAmount': item.unitAmount,
              'totalAmount': item.totalAmount,
            },
        ],
      },
    );
    return _quoteFromJson(json);
  }

  @override
  Future<QuoteDraft> regenerateQuote({
    required String token,
    required String quoteId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
    String aiEditMode = 'replace',
  }) async {
    final json = await _json(
      'PATCH',
      '/quotes/$quoteId',
      token: token,
      body: {
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerLocation': customerLocation,
        'prompt': prompt,
        'aiEditMode': aiEditMode,
        'collectDeposit': collectDeposit,
      },
    );
    return _quoteFromJson(json);
  }

  @override
  Future<void> sendQuote({
    required String token,
    required String quoteId,
    required String channel,
    String? destination,
  }) async {
    final body = <String, dynamic>{'channel': channel};
    if (destination != null) {
      body['destination'] = destination;
    }

    await _json('POST', '/quotes/$quoteId/send', token: token, body: body);
  }

  @override
  Future<void> archiveQuote({
    required String token,
    required String quoteId,
  }) async {
    await _json('POST', '/quotes/$quoteId/archive', token: token);
  }

  @override
  Future<void> deleteQuote({
    required String token,
    required String quoteId,
  }) async {
    await _empty('DELETE', '/quotes/$quoteId', token: token);
  }

  @override
  Future<List<QuoteDraft>> listQuotes({required String token}) async {
    final json = await _json('GET', '/quotes', token: token);
    return [
      for (final q in (json['quotes'] as List<dynamic>? ?? const []))
        _quoteFromJson(q as Map<String, dynamic>),
    ];
  }

  @override
  Future<QuoteListPage> listQuotePage({
    required String token,
    required String filter,
    required int limit,
    required int offset,
    String? search,
    String? serviceLine,
  }) async {
    final params = {
      'filter': filter,
      'limit': '$limit',
      'offset': '$offset',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (serviceLine != null && serviceLine.trim().isNotEmpty)
        'serviceLine': serviceLine.trim(),
    };
    final query = params.entries
        .map(
          (entry) =>
              '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(entry.value)}',
        )
        .join('&');
    final json = await _json('GET', '/quotes?$query', token: token);
    return QuoteListPage(
      quotes: [
        for (final q in (json['quotes'] as List<dynamic>? ?? const []))
          _quoteFromJson(q as Map<String, dynamic>),
      ],
      total: (json['total'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? limit,
      offset: (json['offset'] as num?)?.toInt() ?? offset,
      categories: [
        for (final category
            in (json['categories'] as List<dynamic>? ?? const []))
          if (category is String && category.trim().isNotEmpty) category.trim(),
      ],
    );
  }

  @override
  Future<DashboardSnapshot> fetchDashboard({required String token}) async {
    final json = await _json('GET', '/dashboard', token: token);
    return _dashboardFromJson(json);
  }

  @override
  Future<EarningsSnapshot> fetchEarnings({required String token}) async {
    final json = await _json('GET', '/earnings', token: token);
    return _earningsFromJson(json);
  }

  @override
  Future<QuoteDetailResult> fetchQuoteDetail({
    required String token,
    required String quoteId,
  }) async {
    final json = await _json('GET', '/quotes/$quoteId/detail', token: token);
    final quote = _quoteFromJson(json['quote'] as Map<String, dynamic>);
    final timeline = [
      for (final e in (json['timeline'] as List<dynamic>? ?? const []))
        QuoteTimelineEvent.fromJson(e as Map<String, dynamic>),
    ];
    return QuoteDetailResult(quote: quote, timeline: timeline);
  }

  @override
  Future<void> upsertPushToken({
    required String token,
    required String fcmToken,
    required String platform,
    String? appVersion,
    String? deviceId,
  }) async {
    final body = <String, dynamic>{'token': fcmToken, 'platform': platform};
    if (appVersion != null) {
      body['appVersion'] = appVersion;
    }
    if (deviceId != null) {
      body['deviceId'] = deviceId;
    }
    await _json('PUT', '/providers/me/push-token', token: token, body: body);
  }

  @override
  Future<void> deletePushToken({
    required String token,
    required String fcmToken,
  }) async {
    await _json(
      'DELETE',
      '/providers/me/push-token',
      token: token,
      body: {'token': fcmToken},
    );
  }

  @override
  Future<List<ProviderNotification>> listNotifications({
    required String token,
    int limit = 50,
  }) async {
    final json = await _json(
      'GET',
      '/providers/me/notifications?limit=$limit',
      token: token,
    );
    final list = json['notifications'] as List<dynamic>? ?? const [];
    return [
      for (final row in list)
        ProviderNotification.fromJson(row as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> markNotificationRead({
    required String token,
    required String notificationId,
  }) async {
    await _json(
      'POST',
      '/providers/me/notifications/$notificationId/read',
      token: token,
    );
  }

  @override
  Future<void> deleteNotification({
    required String token,
    required String notificationId,
  }) async {
    await _json(
      'DELETE',
      '/providers/me/notifications/$notificationId',
      token: token,
    );
  }
}

class OfflineQuoteProApiClient implements QuoteProApiClient {
  const OfflineQuoteProApiClient();

  @override
  Future<ApiSession> createSession({required String channel}) async {
    return const ApiSession(
      token: 'offline-token',
      provider: ProviderProfile(),
    );
  }

  @override
  Future<ApiSession> signInWithGoogle({
    required String idToken,
    String? token,
  }) async {
    return const ApiSession(
      token: 'offline-google-token',
      provider: ProviderProfile(
        businessName: 'Offline User',
        googleEmail: 'offline@quotepro.cloud',
        hasAccount: true,
      ),
    );
  }

  @override
  Future<ProviderProfile> getProviderProfile({required String token}) async {
    return const ProviderProfile(
      accountPhone: '+2340000000000',
      hasAccount: true,
      hasPin: true,
    );
  }

  @override
  Future<List<CompanyProfile>> listCompanies({required String token}) async {
    return const [
      CompanyProfile(
        id: 'offline-company',
        businessName: 'Tolu Plumbing Services',
        serviceLine: 'Licensed plumber',
        customerPhone: '+2340000000000',
        isDefault: true,
      ),
    ];
  }

  @override
  Future<CompanyProfile> createCompany({
    required String token,
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    return CompanyProfile(
      id: 'offline-company',
      businessName: businessName,
      serviceLine: serviceLine,
      customerPhone: customerPhone,
      logoUrl: logoUrl,
      isDefault: true,
    );
  }

  @override
  Future<CompanyProfile> updateCompany({
    required String token,
    required String companyId,
    required String businessName,
    required String serviceLine,
    String customerPhone = '',
    String? logoUrl,
  }) async {
    return CompanyProfile(
      id: companyId,
      businessName: businessName,
      serviceLine: serviceLine,
      customerPhone: customerPhone,
      logoUrl: logoUrl,
      isDefault: true,
    );
  }

  @override
  Future<CompanyProfile> uploadCompanyLogo({
    required String token,
    required String companyId,
    required String filePath,
  }) async {
    return CompanyProfile(
      id: companyId,
      businessName: 'Tolu Plumbing Services',
      serviceLine: 'Licensed plumber',
      logoUrl: 'file://$filePath',
      isDefault: true,
    );
  }

  @override
  Future<OtpStartResult> startPhoneOtp({required String phone}) async {
    return OtpStartResult(
      phone: phone,
      expiresAt: DateTime.now()
          .add(const Duration(minutes: 10))
          .toIso8601String(),
      channel: 'whatsapp',
      delivered: false,
      code: '123456',
    );
  }

  @override
  Future<ApiSession> verifyPhoneOtp({
    required String phone,
    required String code,
    String? token,
  }) async {
    return ApiSession(
      token: token ?? 'offline-token',
      provider: ProviderProfile(
        customerPhone: phone,
        accountPhone: phone,
        hasAccount: true,
      ),
    );
  }

  @override
  Future<ApiSession> loginWithPin({
    required String phone,
    required String pin,
  }) async {
    return ApiSession(
      token: 'offline-token',
      provider: ProviderProfile(
        customerPhone: phone,
        accountPhone: phone,
        hasAccount: true,
        hasPin: true,
      ),
    );
  }

  @override
  Future<ProviderProfile> setAccountPin({
    required String token,
    required String pin,
  }) async {
    return const ProviderProfile(hasAccount: true, hasPin: true);
  }

  @override
  Future<ProviderProfile> saveProviderProfile({
    required String token,
    required String businessName,
    required String serviceLine,
    required String customerPhone,
  }) async {
    return ProviderProfile(
      businessName: businessName,
      serviceLine: serviceLine,
      customerPhone: customerPhone,
    );
  }

  @override
  Future<ProviderProfile> savePayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  }) async {
    return ProviderProfile(
      hasPayoutAccount: true,
      payoutBankName: bankName,
      payoutAccountLast4: accountNumber.substring(accountNumber.length - 4),
    );
  }

  @override
  Future<List<PayoutBank>> listPayoutBanks({required String token}) async {
    return const [
      PayoutBank(name: 'Access Bank', code: '044'),
      PayoutBank(name: 'First Bank of Nigeria', code: '011'),
      PayoutBank(name: 'Guaranty Trust Bank', code: '058'),
    ];
  }

  @override
  Future<PayoutAccountResolution> resolvePayoutAccount({
    required String token,
    required String bankCode,
    required String accountNumber,
  }) async {
    return PayoutAccountResolution(
      accountNumber: accountNumber,
      accountName: 'Verified Paystack Account',
    );
  }

  @override
  Future<List<PayoutAccount>> listPayoutAccounts({
    required String token,
  }) async {
    return const [];
  }

  @override
  Future<PayoutAccount> createPayoutAccount({
    required String token,
    required String bankName,
    required String bankCode,
    required String accountNumber,
  }) async {
    return PayoutAccount(
      id: 'offline-payout',
      bankName: bankName,
      accountLast4: accountNumber.substring(accountNumber.length - 4),
      isDefault: true,
    );
  }

  @override
  Future<PayoutAccount> setDefaultPayoutAccount({
    required String token,
    required String payoutAccountId,
  }) async {
    return PayoutAccount(
      id: payoutAccountId,
      bankName: 'GTBank',
      accountLast4: '2018',
      isDefault: true,
    );
  }

  @override
  Future<QuoteDraft> createQuote({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
  }) async {
    return QuoteDraft.empty().copyWith(
      customerName: customerName,
      customerPhone: customerPhone,
      customerLocation: customerLocation,
      companyId: companyId ?? 'offline-company',
      companyName: 'Tolu Plumbing Services',
      companyServiceLine: 'Licensed plumber',
      prompt: prompt,
      jobTitle: 'Full bathroom re-piping',
      collectDeposit: collectDeposit,
      items: seededLineItems(),
    );
  }

  @override
  Future<QuoteDraft> createQuoteFromTemplate({
    required String token,
    String? companyId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required String jobTitle,
    required String description,
    required bool collectDeposit,
    required List<QuoteLineItem> items,
  }) async {
    return QuoteDraft.empty().copyWith(
      customerName: customerName,
      customerPhone: customerPhone,
      customerLocation: customerLocation,
      companyId: companyId ?? 'offline-company',
      companyName: 'Tolu Plumbing Services',
      companyServiceLine: 'Licensed plumber',
      prompt: prompt,
      jobTitle: jobTitle,
      collectDeposit: collectDeposit,
      items: items,
    );
  }

  @override
  Future<QuoteDraft> getOrCreateQuoteEditDraft({
    required String token,
    required String quoteId,
  }) async {
    return QuoteDraft.empty().copyWith(id: quoteId, items: seededLineItems());
  }

  @override
  Future<QuoteDraft> updateQuoteDeposit({
    required String token,
    required String quoteId,
    required bool collectDeposit,
  }) async {
    return QuoteDraft.empty().copyWith(
      id: quoteId,
      collectDeposit: collectDeposit,
    );
  }

  @override
  Future<QuoteDraft> updateQuoteContent({
    required String token,
    required String quoteId,
    required String jobTitle,
    required String description,
    required List<QuoteLineItem> items,
  }) async {
    return QuoteDraft.empty().copyWith(
      id: quoteId,
      jobTitle: jobTitle,
      prompt: description,
      items: items,
    );
  }

  @override
  Future<QuoteDraft> regenerateQuote({
    required String token,
    required String quoteId,
    required String customerName,
    required String customerPhone,
    required String customerLocation,
    required String prompt,
    required bool collectDeposit,
    String aiEditMode = 'replace',
  }) async {
    return QuoteDraft.empty().copyWith(
      id: quoteId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerLocation: customerLocation,
      prompt: prompt,
      jobTitle: 'Full bathroom re-piping',
      collectDeposit: collectDeposit,
      items: seededLineItems(),
    );
  }

  @override
  Future<void> sendQuote({
    required String token,
    required String quoteId,
    required String channel,
    String? destination,
  }) async {}

  @override
  Future<void> archiveQuote({
    required String token,
    required String quoteId,
  }) async {}

  @override
  Future<void> deleteQuote({
    required String token,
    required String quoteId,
  }) async {}

  @override
  Future<List<QuoteDraft>> listQuotes({required String token}) async {
    return const [];
  }

  @override
  Future<QuoteListPage> listQuotePage({
    required String token,
    required String filter,
    required int limit,
    required int offset,
    String? search,
    String? serviceLine,
  }) async {
    return QuoteListPage(
      quotes: const [],
      total: 0,
      limit: limit,
      offset: offset,
      categories: const [],
    );
  }

  @override
  Future<DashboardSnapshot> fetchDashboard({required String token}) async {
    return const DashboardSnapshot(
      paidTotal: 0,
      quoteCount: 0,
      activeCount: 0,
      acceptedCount: 0,
      recentQuotes: [],
    );
  }

  @override
  Future<EarningsSnapshot> fetchEarnings({required String token}) async {
    return const EarningsSnapshot(
      paidAmount: 0,
      paidCount: 0,
      topCustomers: [],
    );
  }

  @override
  Future<QuoteDetailResult> fetchQuoteDetail({
    required String token,
    required String quoteId,
  }) async {
    return QuoteDetailResult(
      quote: QuoteDraft.empty().copyWith(id: quoteId),
      timeline: const [],
    );
  }

  @override
  Future<void> upsertPushToken({
    required String token,
    required String fcmToken,
    required String platform,
    String? appVersion,
    String? deviceId,
  }) async {}

  @override
  Future<void> deletePushToken({
    required String token,
    required String fcmToken,
  }) async {}

  @override
  Future<List<ProviderNotification>> listNotifications({
    required String token,
    int limit = 50,
  }) async {
    return const [];
  }

  @override
  Future<void> markNotificationRead({
    required String token,
    required String notificationId,
  }) async {}

  @override
  Future<void> deleteNotification({
    required String token,
    required String notificationId,
  }) async {}
}

MediaType _logoContentType(String filePath) {
  final extension = filePath.split('.').last.toLowerCase();
  return switch (extension) {
    'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
    'png' => MediaType('image', 'png'),
    'webp' => MediaType('image', 'webp'),
    _ => MediaType('application', 'octet-stream'),
  };
}

class QuoteProApiException implements Exception {
  QuoteProApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'QuoteProApiException($statusCode): $body';
}

CompanyProfile _companyFromJson(Map<String, dynamic> json) {
  return CompanyProfile(
    id: json['id'] as String,
    providerId: (json['providerId'] as String?) ?? '',
    businessName: (json['businessName'] as String?) ?? '',
    serviceLine: (json['serviceLine'] as String?) ?? '',
    customerPhone: (json['customerPhone'] as String?) ?? '',
    logoUrl: json['logoUrl'] as String?,
    isDefault: (json['isDefault'] as bool?) ?? false,
  );
}

PayoutAccount _payoutAccountFromJson(Map<String, dynamic> json) {
  return PayoutAccount(
    id: json['id'] as String,
    providerId: (json['providerId'] as String?) ?? '',
    bankName: (json['bankName'] as String?) ?? '',
    accountLast4: (json['accountLast4'] as String?) ?? '',
    accountName: json['accountName'] as String?,
    isDefault: (json['isDefault'] as bool?) ?? false,
  );
}

ProviderProfile _profileFromJson(Map<String, dynamic> json) {
  return ProviderProfile(
    businessName: (json['businessName'] as String?) ?? '',
    serviceLine: (json['serviceLine'] as String?) ?? '',
    customerPhone: (json['customerPhone'] as String?) ?? '',
    accountPhone: json['accountPhone'] as String?,
    googleEmail: json['googleEmail'] as String?,
    googlePictureUrl: json['googlePictureUrl'] as String?,
    hasAccount: (json['hasAccount'] as bool?) ?? false,
    hasPin: (json['hasPin'] as bool?) ?? false,
    hasLogo: (json['hasLogo'] as bool?) ?? false,
    hasPayoutAccount: (json['hasPayoutAccount'] as bool?) ?? false,
    payoutBankName: json['payoutBankName'] as String?,
    payoutAccountLast4: json['payoutAccountLast4'] as String?,
  );
}

DashboardSnapshot _dashboardFromJson(Map<String, dynamic> json) {
  return DashboardSnapshot(
    paidTotal: (json['paidTotal'] as num?)?.toInt() ?? 0,
    quoteCount: (json['quoteCount'] as num?)?.toInt() ?? 0,
    activeCount: (json['activeCount'] as num?)?.toInt() ?? 0,
    acceptedCount: (json['acceptedCount'] as num?)?.toInt() ?? 0,
    recentQuotes: [
      for (final q in (json['recentQuotes'] as List<dynamic>? ?? const []))
        _quoteFromJson(q as Map<String, dynamic>),
    ],
  );
}

EarningsSnapshot _earningsFromJson(Map<String, dynamic> json) {
  return EarningsSnapshot(
    paidAmount: (json['paidAmount'] as num?)?.toInt() ?? 0,
    paidCount: (json['paidCount'] as num?)?.toInt() ?? 0,
    topCustomers: [
      for (final row in (json['topCustomers'] as List<dynamic>? ?? const []))
        EarningsTopCustomer(
          name: (row as Map<String, dynamic>)['name'] as String? ?? '',
          amount: (row['amount'] as num?)?.toInt() ?? 0,
        ),
    ],
  );
}

QuoteDraft _quoteFromJson(Map<String, dynamic> json) {
  final company = json['company'];
  final companyJson = company is Map<String, dynamic> ? company : null;
  return QuoteDraft(
    id: json['id'] as String,
    publicSlug: (json['publicSlug'] as String?) ?? '',
    customerName: (json['customerName'] as String?) ?? '',
    customerPhone: (json['customerPhone'] as String?) ?? '',
    customerLocation: (json['customerLocation'] as String?) ?? '',
    companyId: (companyJson?['id'] as String?) ?? '',
    companyName: (companyJson?['businessName'] as String?) ?? '',
    companyServiceLine: (companyJson?['serviceLine'] as String?) ?? '',
    companyLogoUrl: companyJson?['logoUrl'] as String?,
    jobTitle: (json['jobTitle'] as String?) ?? '',
    prompt: (json['description'] as String?) ?? '',
    collectDeposit: (json['collectDeposit'] as bool?) ?? true,
    status: (json['status'] as String?) ?? 'draft',
    validUntil: json['validUntil'] as String?,
    items: [
      for (final item in (json['items'] as List<dynamic>? ?? const []))
        QuoteLineItem(
          id: (item as Map<String, dynamic>)['id'] as String,
          title: item['title'] as String,
          quantityLabel: item['quantityLabel'] as String,
          unitAmount: item['unitAmount'] as int,
          totalAmount: item['totalAmount'] as int,
        ),
    ],
  );
}
