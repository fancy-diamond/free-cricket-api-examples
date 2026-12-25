import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_cricket_scores/main.dart';

void main() {
  testWidgets('shows a live match from the free API', (tester) async {
    final client = MockClient((req) async {
      if (req.headers['X-API-Key'] != 'fo_free_test') return http.Response('{"message":"unauthorized"}', 401);
      if (req.url.path.endsWith('/matches')) {
        return http.Response(jsonEncode({'matches': [{'id': 'ev_a', 'name': 'India v Australia', 'competition': 'ODI', 'hasScore': true}]}), 200);
      }
      return http.Response(jsonEncode({'score': {'teams': [{'name': 'India', 'score': '212-3', 'overs': '40.2'}, {'name': 'Australia'}], 'status': 'India won the toss', 'lastBalls': ['4', 'W']}}), 200);
    });
    await tester.pumpWidget(LiveCricketApp(api: FreeCricketApi('fo_free_test', client: client)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('India'), findsOneWidget);
    expect(find.text('212-3 (40.2)'), findsOneWidget);
    expect(find.text('Yet to bat'), findsOneWidget);
    expect(find.text('W'), findsOneWidget);
  });
}
