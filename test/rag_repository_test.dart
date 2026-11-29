import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rag_docs_app/models/document_item.dart';
import 'package:rag_docs_app/models/query_result.dart';
import 'package:rag_docs_app/repositories/rag_repository.dart';

RagRepository repoReturning(int status, Object body) {
  final client = MockClient(
    (request) async => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    ),
  );
  return RagRepository(client: client, baseUrl: 'http://test');
}

void main() {
  test('parses the document list', () async {
    final repo = repoReturning(200, [
      {'filename': 'my_file.pdf', 'chunks': 5, 'indexed_pages': 2},
    ]);
    final docs = await repo.fetchDocuments();
    expect(docs.single.filename, 'my_file.pdf');
    expect(docs.single.title, 'my file');
    expect(docs.single.indexedPages, 2);
  });

  test('maps ok, abstained and degraded statuses', () async {
    final expected = {
      'ok': QueryStatus.ok,
      'abstained': QueryStatus.abstained,
      'degraded': QueryStatus.degraded,
    };
    for (final entry in expected.entries) {
      final repo = repoReturning(200, {
        'answer': null,
        'sources': [],
        'status': entry.key,
        'message': null,
      });
      final result = await repo.ask(question: 'q', filename: 'a.pdf');
      expect(result.status, entry.value);
    }
  });

  test('sends the question and the document scope', () async {
    Map<String, dynamic>? sent;
    final client = MockClient((request) async {
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'answer': 'x', 'sources': [], 'status': 'ok'}), 200);
    });
    final repo = RagRepository(client: client, baseUrl: 'http://test');
    await repo.ask(question: 'How often?', filename: 'a.pdf');
    expect(sent, {'question': 'How often?', 'filename': 'a.pdf', 'top_k': 3});
  });

  test('turns an API error detail into an ApiException', () async {
    final repo = repoReturning(404, {'detail': 'Document not found: nope.pdf'});
    expect(
      () => repo.ask(question: 'q', filename: 'nope.pdf'),
      throwsA(
        isA<ApiException>().having((e) => e.message, 'message', 'Document not found: nope.pdf'),
      ),
    );
  });

  test('reports an unreachable server', () async {
    final client = MockClient((request) async => throw Exception('offline'));
    final repo = RagRepository(client: client, baseUrl: 'http://test');
    expect(
      () => repo.fetchDocuments(),
      throwsA(
        isA<ApiException>().having((e) => e.message, 'message', contains('Cannot reach')),
      ),
    );
  });
  
    test('splits camelCase words in titles', () {
    const doc = DocumentItem(
      filename: 'WHS_Accident_incidentReportingInvestigation.pdf',
      chunks: 1,
      indexedPages: 1,
    );
    expect(doc.title, 'WHS Accident incident Reporting Investigation');
  });
}