import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:wayl_pay/wayl_pay.dart';

void main() {
  group('WaylPayClient', () {
    test('adds authentication header and repeats array query values', () async {
      late http.Request capturedRequest;

      final client = WaylPayClient(
        apiKey: 'secret-key',
        httpClient: MockClient((request) async {
          capturedRequest = request;

          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[],
              'message': 'ok',
            }),
            200,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      final response = await client.links.list(
        const ListLinksQuery(
          take: 10,
          skip: 5,
          statuses: {LinkStatus.pending, LinkStatus.complete},
        ),
      );

      expect(response.message, 'ok');
      expect(capturedRequest.headers['x-wayl-authentication'], 'secret-key');
      expect(capturedRequest.url.queryParameters['take'], '10');
      expect(capturedRequest.url.queryParameters['skip'], '5');
      expect(
        capturedRequest.url.queryParametersAll['statuses'],
        containsAll(<String>['Pending', 'Complete']),
      );
    });

    test('serializes create link requests and parses the response', () async {
      final client = WaylPayClient(
        apiKey: 'secret-key',
        httpClient: MockClient((request) async {
          final payload = jsonDecode(request.body) as Map<String, dynamic>;

          expect(payload['referenceId'], 'ref-001');
          expect(payload['env'], 'test');
          expect(payload['lineItem'], isA<List<dynamic>>());

          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <String, dynamic>{
                'referenceId': 'ref-001',
                'id': 'link_123',
                'status': 'Created',
                'url': 'https://pay.thewayl.com/l/ref-001',
              },
              'message': 'created',
            }),
            201,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      final response = await client.links.create(
        CreateLinkRequest(
          env: LinkEnvironment.test,
          referenceId: 'ref-001',
          total: 1000,
          lineItems: const <LinkLineItem>[
            LinkLineItem(
              label: 'Service fee',
              amount: 1000,
              type: LinkLineItemType.increase,
            ),
          ],
        ),
      );

      expect(response.message, 'created');
      expect(response.data.id, 'link_123');
      expect(response.data.status, LinkStatus.created);
      expect(response.data.url, Uri.parse('https://pay.thewayl.com/l/ref-001'));
    });

    test('parses batch link lookup responses', () async {
      final client = WaylPayClient(
        apiKey: 'secret-key',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'referenceId': 'ref-001',
                  'id': 'link_1',
                  'status': 'Pending',
                },
              ],
              'message': 'Found 1 link',
              'totalRequested': 2,
              'totalFound': 1,
            }),
            200,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      final result = await client.links.batchGet(
        const BatchLinksRequest(<String>['ref-001', 'ref-002']),
      );

      expect(result.totalRequested, 2);
      expect(result.totalFound, 1);
      expect(result.data.single.status, LinkStatus.pending);
    });

    test('throws structured validation errors', () async {
      final client = WaylPayClient(
        apiKey: 'secret-key',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Validation failed',
              'errors': <Map<String, dynamic>>[
                <String, dynamic>{
                  'code': 'too_small',
                  'path': <String>['reason'],
                  'message': 'Reason must be at least 100 characters.',
                },
              ],
            }),
            422,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }),
      );

      expect(
        () => client.refunds.create(
          const CreateRefundRequest(
            referenceId: 'ref-001',
            reason: 'short',
            amount: 1000,
          ),
        ),
        throwsA(
          isA<WaylApiException>()
              .having((error) => error.statusCode, 'statusCode', 422)
              .having((error) => error.errors.single.path, 'path', <String>[
                'reason',
              ]),
        ),
      );
    });
  });
}
