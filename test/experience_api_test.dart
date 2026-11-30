import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportfolio_mobile/models/experience.dart';
import 'package:myportfolio_mobile/services/api_client.dart';

void main() {
  test('session login sends Django cookies and CSRF when creating experience', () async {
    final client = ApiClient(baseUrl: 'http://localhost:8000', client: MockClient((request) async {
      if (request.url.path == '/login/' && request.method == 'GET') {
        return http.Response('', 200, headers: {'set-cookie': 'csrftoken=oldcsrf; Path=/; SameSite=Lax'});
      }
      if (request.url.path == '/login/' && request.method == 'POST') {
        expect(request.headers['cookie'], contains('csrftoken=oldcsrf'));
        expect(request.bodyFields['csrfmiddlewaretoken'], 'oldcsrf');
        return http.Response('', 302, headers: {'set-cookie': 'csrftoken=newcsrf; Path=/, sessionid=session123; HttpOnly; Path=/'});
      }
      expect(request.url.path, '/api/v1/experiences/');
      expect(request.headers['cookie'], 'sessionid=session123; csrftoken=newcsrf');
      expect(request.headers['x-csrftoken'], 'newcsrf');
      final data = jsonDecode(request.body) as Map<String, dynamic>;
      expect(data['category'], 'internship');
      expect(data, isNot(contains('status')));
      return http.Response(jsonEncode({
        ...data, 'id': 'abc', 'category_display': 'Internship',
        'is_current': true, 'duration': 0,
      }), 201);
    }));
    await client.loginSession('owner', 'password');
    final experience = await client.createExperience(const Experience(title: 'Title', description: 'Description', category: 'internship'));
    expect(experience.ongoing, isTrue);
    expect(experience.categoryDisplay, 'Internship');
    client.close();
  });
}
