import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider_mobile/src/models/provider_notification.dart';
import 'package:provider_mobile/src/services/quotepro_api_client.dart';

void main() {
  test('listPayoutBanks reads Paystack-backed bank list', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({
          'banks': [
            {'name': 'Guaranty Trust Bank', 'code': '058'},
            {'name': 'Access Bank', 'code': '044'},
          ],
        }),
        200,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final banks = await api.listPayoutBanks(token: 'session-token');

    expect(capturedRequest.method, 'GET');
    expect(capturedRequest.url.path, '/payout-banks');
    expect(capturedRequest.headers['authorization'], 'Bearer session-token');
    expect(banks.map((bank) => bank.code), ['058', '044']);
  });

  test('createPayoutAccount sends bank code and full account number', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({
          'id': 'payout-1',
          'bankName': 'Guaranty Trust Bank',
          'accountLast4': '2018',
          'accountName': 'ADE FEMI',
          'isDefault': true,
        }),
        201,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final account = await api.createPayoutAccount(
      token: 'session-token',
      bankName: 'Guaranty Trust Bank',
      bankCode: '058',
      accountNumber: '0123452018',
    );

    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/payout-accounts');
    expect(capturedRequest.headers['authorization'], 'Bearer session-token');
    expect(jsonDecode(capturedRequest.body), {
      'bankName': 'Guaranty Trust Bank',
      'bankCode': '058',
      'accountNumber': '0123452018',
    });
    expect(account.accountLast4, '2018');
    expect(account.accountName, 'ADE FEMI');
  });

  test('resolvePayoutAccount sends bank code and account number', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({'accountNumber': '0123452018', 'accountName': 'ADE FEMI'}),
        200,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final resolved = await api.resolvePayoutAccount(
      token: 'session-token',
      bankCode: '058',
      accountNumber: '0123452018',
    );

    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/payout-accounts/resolve');
    expect(capturedRequest.headers['authorization'], 'Bearer session-token');
    expect(jsonDecode(capturedRequest.body), {
      'bankCode': '058',
      'accountNumber': '0123452018',
    });
    expect(resolved.accountName, 'ADE FEMI');
  });

  test('uploadCompanyLogo sends image content type for png files', () async {
    final tempDir = await Directory.systemTemp.createTemp('quotepro-logo-test');
    addTearDown(() => tempDir.delete(recursive: true));

    final logoFile = File('${tempDir.path}/logo.png');
    await logoFile.writeAsBytes([137, 80, 78, 71]);

    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({
          'id': 'company-1',
          'businessName': 'Adefemi Consult',
          'serviceLine': 'AC / HVAC',
          'customerPhone': '09032658225',
          'logoUrl': 'https://cdn.example.com/logo.png',
          'isDefault': true,
        }),
        200,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    await api.uploadCompanyLogo(
      token: 'session-token',
      companyId: 'company-1',
      filePath: logoFile.path,
    );

    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/companies/company-1/logo');
    expect(capturedRequest.headers['authorization'], 'Bearer session-token');
    expect(
      latin1.decode(capturedRequest.bodyBytes),
      contains('content-type: image/png'),
    );
  });

  test('upsertPushToken sends PUT with token and platform', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(jsonEncode({'ok': true}), 200);
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    await api.upsertPushToken(
      token: 'session-token',
      fcmToken: 'fcm-abc',
      platform: 'android',
    );

    expect(capturedRequest.method, 'PUT');
    expect(capturedRequest.url.path, '/providers/me/push-token');
    expect(capturedRequest.headers['authorization'], 'Bearer session-token');
    expect(jsonDecode(capturedRequest.body), {
      'token': 'fcm-abc',
      'platform': 'android',
    });
  });

  test('listNotifications parses notifications wrapper', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/providers/me/notifications');
      return http.Response(
        jsonEncode({
          'notifications': [
            {
              'id': 'n1',
              'quoteId': 'q1',
              'kind': 'viewed',
              'title': 'T',
              'body': 'B',
              'readAt': null,
              'createdAt': '2026-01-01T12:00:00.000Z',
            },
          ],
        }),
        200,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final items = await api.listNotifications(token: 'session-token');

    expect(items, hasLength(1));
    expect(items.single, isA<ProviderNotification>());
    expect(items.single.id, 'n1');
    expect(items.single.quoteId, 'q1');
    expect(items.single.isUnread, isTrue);
  });

  test('regenerateQuote sends applyAdditionalInfo mode when requested', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({
          'id': 'Q-101',
          'publicSlug': 'PUB-101',
          'customerName': 'Ada',
          'customerPhone': '+2348000000000',
          'customerLocation': 'Lagos',
          'jobTitle': 'Updated work',
          'description': 'Add extra sink repair',
          'subtotalAmount': 100000,
          'vatAmount': 7500,
          'totalAmount': 107500,
          'depositAmount': 53750,
          'collectDeposit': true,
          'status': 'draft',
          'validUntil': '2026-05-30',
          'items': [],
        }),
        200,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    await api.regenerateQuote(
      token: 'session-token',
      quoteId: 'Q-101',
      customerName: 'Ada',
      customerPhone: '+2348000000000',
      customerLocation: 'Lagos',
      prompt: 'Add extra sink repair',
      collectDeposit: true,
      aiEditMode: 'applyAdditionalInfo',
    );

    expect(capturedRequest.method, 'PATCH');
    expect(capturedRequest.url.path, '/quotes/Q-101');
    expect(jsonDecode(capturedRequest.body), containsPair('aiEditMode', 'applyAdditionalInfo'));
  });

  test('signInWithGoogle posts the ID token and parses the session', () async {
    late http.Request capturedRequest;
    final client = MockClient((request) async {
      capturedRequest = request;
      return http.Response(
        jsonEncode({
          'token': 'google-session',
          'provider': {
            'id': 'provider-1',
            'businessName': 'Ada Lovelace',
            'serviceLine': '',
            'customerPhone': '',
            'googleEmail': 'ada@example.com',
            'googlePictureUrl': 'https://example.com/p.png',
            'hasAccount': true,
            'hasPin': false,
            'hasLogo': false,
            'hasPayoutAccount': false,
          },
        }),
        201,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final session = await api.signInWithGoogle(
      idToken: 'google-id-token',
      token: 'draft-token',
    );

    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/auth/google');
    expect(capturedRequest.headers['authorization'], 'Bearer draft-token');
    expect(jsonDecode(capturedRequest.body), {'idToken': 'google-id-token'});
    expect(session.token, 'google-session');
    expect(session.provider.googleEmail, 'ada@example.com');
    expect(session.provider.googlePictureUrl, 'https://example.com/p.png');
    expect(session.provider.hasAccount, isTrue);
  });

  test('startPhoneOtp parses delivery metadata returned by the backend', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/auth/otp/start');
      expect(jsonDecode(request.body), {'phone': '+2348032214490'});
      return http.Response(
        jsonEncode({
          'phone': '+2348032214490',
          'expiresAt': '2026-05-13T09:00:00.000Z',
          'channel': 'whatsapp',
          'delivered': true,
        }),
        201,
      );
    });

    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final result = await api.startPhoneOtp(phone: '+2348032214490');

    expect(result.channel, 'whatsapp');
    expect(result.delivered, isTrue);
    expect(result.code, isNull);
    expect(result.expiresAt, '2026-05-13T09:00:00.000Z');
  });

  test(
    'startPhoneOtp falls back to defaults when backend omits metadata',
    () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode({}), 201),
      );
      final api = HttpQuoteProApiClient(
        baseUrl: 'http://localhost:4000',
        httpClient: client,
      );

      final result = await api.startPhoneOtp(phone: '+2348032214490');

      expect(result.phone, '+2348032214490');
      expect(result.channel, 'whatsapp');
      expect(result.delivered, isFalse);
      expect(result.expiresAt, '');
      expect(result.code, isNull);
    },
  );

  test('startPhoneOtp surfaces a dev code when the backend exposes it', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'phone': '+2348032214490',
          'expiresAt': '2026-05-13T09:00:00.000Z',
          'channel': 'whatsapp',
          'delivered': false,
          'code': '654321',
        }),
        201,
      ),
    );
    final api = HttpQuoteProApiClient(
      baseUrl: 'http://localhost:4000',
      httpClient: client,
    );

    final result = await api.startPhoneOtp(phone: '+2348032214490');

    expect(result.code, '654321');
    expect(result.delivered, isFalse);
  });
}
