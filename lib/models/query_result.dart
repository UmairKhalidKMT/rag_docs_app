enum QueryStatus { ok, abstained, degraded }

class SourceItem {
  const SourceItem({required this.filename, required this.page});

  factory SourceItem.fromJson(Map<String, dynamic> json) {
    return SourceItem(
      filename: json['filename'] as String,
      page: (json['page'] as num).toInt(),
    );
  }

  final String filename;
  final int page;
}

class QueryResult {
  const QueryResult({
    required this.answer,
    required this.sources,
    required this.status,
    this.message,
  });

  factory QueryResult.fromJson(Map<String, dynamic> json) {
    final rawSources = (json['sources'] as List<dynamic>?) ?? const <dynamic>[];
    return QueryResult(
      answer: json['answer'] as String?,
      sources: rawSources
          .map((e) => SourceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: _statusFrom(json['status'] as String?),
      message: json['message'] as String?,
    );
  }

  final String? answer;
  final List<SourceItem> sources;
  final QueryStatus status;
  final String? message;

  static QueryStatus _statusFrom(String? raw) {
    switch (raw) {
      case 'abstained':
        return QueryStatus.abstained;
      case 'degraded':
        return QueryStatus.degraded;
      default:
        return QueryStatus.ok;
    }
  }
}