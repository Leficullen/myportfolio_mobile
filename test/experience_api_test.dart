import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportfolio_mobile/models/experience.dart';
import 'package:myportfolio_mobile/services/api_client.dart';

void main() {
  const payload = {
    'id': 'abc',
    'title': 'Internship',
    'description': 'Worked on a project',
    'category': 'internship',
    'category_display': 'Internship',
    'thumbnail': null,
    'started_at': null,
    'ended_at': null,
    'is_current': true,
    'duration': 0,
  };

  test('experience list is public and creation sends a token', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com',
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/experiences/');
        if (request.method == 'GET') {
          expect(request.headers.containsKey('authorization'), isFalse);
          return http.Response(jsonEncode([payload]), 200);
        }
        expect(request.headers['authorization'], 'Token secret');
        expect(jsonDecode(request.body), isNot(contains('id')));
        expect(jsonDecode(request.body), isNot(contains('is_current')));
        return http.Response(jsonEncode(payload), 201);
      }),
    );
    final experience = (await api.getExperiences()).single;
    expect(experience.categoryDisplay, 'Internship');
    expect(experience.ongoing, isTrue);
    expect((await api.createExperience(experience, token: 'secret')).id, 'abc');
    api.close();
  });

  test('experience creation surfaces an expired token', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 401)),
    );
    await expectLater(
      api.createExperience(
        const Experience(
          title: 'Title',
          description: 'Description',
          category: 'internship',
        ),
        token: 'expired',
      ),
      throwsA(
        isA<ApiException>().having((error) => error.statusCode, 'status', 401),
      ),
    );
    api.close();
  });
}
