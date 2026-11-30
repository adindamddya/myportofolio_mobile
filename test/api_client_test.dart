import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  group('ApiClient Education Tests', () {
    test('fetchEducations parses snake_case JSON correctly', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/educations/');
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'school': 'Universitas Indonesia',
              'degree': 'Bachelor',
              'field_of_study': 'Information Systems',
              'start_year': 2025,
              'end_year': null,
              'star_count': 3,
              'is_starred': false,
              'starred_by_names': 'alice, bob',
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = ApiClient(
        httpClient: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      final list = await client.fetchEducations();

      expect(list.length, 1);
      expect(list.first.id, 1);
      expect(list.first.school, 'Universitas Indonesia');
      expect(list.first.fieldOfStudy, 'Information Systems');
      expect(list.first.startYear, 2025);
      expect(list.first.endYear, isNull);
      expect(list.first.starCount, 3);
      expect(list.first.isStarred, isFalse);
    });

    test('createEducation sends Authorization header and omits id', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Authorization'], 'Token test-token-123');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('id'), isFalse);
        expect(body.containsKey('star_count'), isFalse);
        expect(body['school'], 'ITB');
        expect(body['field_of_study'], 'Informatics');

        return http.Response(
          jsonEncode({
            'id': 2,
            'school': 'ITB',
            'degree': 'Master',
            'field_of_study': 'Informatics',
            'start_year': 2026,
            'end_year': 2028,
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = ApiClient(
        httpClient: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      final created = await client.createEducation(
        education: const Education(
          school: 'ITB',
          degree: 'Master',
          fieldOfStudy: 'Informatics',
          startYear: 2026,
          endYear: 2028,
        ),
        token: 'test-token-123',
      );

      expect(created.id, 2);
      expect(created.school, 'ITB');
    });

    test('createEducation throws ApiException on 401 Unauthorized', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'detail': 'Invalid token.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = ApiClient(
        httpClient: mockClient,
        baseUrl: 'http://localhost:8000',
      );

      expect(
        () => client.createEducation(
          education: const Education(
            school: 'UI',
            degree: 'S1',
            fieldOfStudy: 'SI',
            startYear: 2025,
          ),
          token: 'expired-token',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid token.'),
        ),
      );
    });

    test('updateEducation sends PATCH with token', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/educations/5/');
        expect(request.headers['Authorization'], 'Token editor-token');
        return http.Response(
          jsonEncode({
            'id': 5,
            'school': 'UI Depok',
            'degree': 'S1',
            'field_of_study': 'SI',
            'start_year': 2025,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = ApiClient(
        httpClient: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      final updated = await client.updateEducation(
        id: 5,
        data: {'school': 'UI Depok'},
        token: 'editor-token',
      );

      expect(updated.school, 'UI Depok');
    });

    test('deleteEducation sends DELETE with token', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/v1/educations/5/');
        expect(request.headers['Authorization'], 'Token owner-token');
        return http.Response('', 204);
      });

      final client = ApiClient(
        httpClient: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      await client.deleteEducation(id: 5, token: 'owner-token');
    });
  });
}
