import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rag_docs_app/core/config/api_config.dart';
import 'package:rag_docs_app/models/document_item.dart';
import 'package:rag_docs_app/models/query_result.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RagRepository {
  RagRepository({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<List<DocumentItem>> fetchDocuments() async {
    final json = await _send(() => _client.get(Uri.parse('$_baseUrl/documents')));
    return (json as List<dynamic>)
        .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<QueryResult> ask({
    required String question,
    required String filename,
    int topK = 3,
  }) async {
    final json = await _send(
      () => _client.post(
        Uri.parse('$_baseUrl/query'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'question': question, 'filename': filename, 'top_k': topK}),
      ),
    );
    return QueryResult.fromJson(json as Map<String, dynamic>);
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const ApiException('The server took too long to answer. Try again in a moment.');
    } catch (_) {
      throw const ApiException(
        'Cannot reach the server. Check that the API is running and the address is correct.',
      );
    }

    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(body);
    }
    throw ApiException(_detailFrom(body) ?? 'Request failed (${response.statusCode}).');
  }

  String? _detailFrom(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } catch (_) {
    }
    return null;
  }
}