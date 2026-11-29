class DocumentItem {
  const DocumentItem({
    required this.filename,
    required this.chunks,
    required this.indexedPages,
  });

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
      filename: json['filename'] as String,
      chunks: (json['chunks'] as num).toInt(),
      indexedPages: (json['indexed_pages'] as num).toInt(),
    );
  }

  final String filename;
  final int chunks;
  final int indexedPages;

    String get title {
    final withoutExtension = filename.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
    return withoutExtension
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
  }
}