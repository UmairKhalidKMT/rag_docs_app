import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rag_docs_app/bindings/app_binding.dart';
import 'package:rag_docs_app/core/theme/app_theme.dart';
import 'package:rag_docs_app/screens/document_detail_screen.dart';
import 'package:rag_docs_app/screens/documents_screen.dart';

void main() => runApp(const RagDocsApp());

class RagDocsApp extends StatelessWidget {
  const RagDocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RAG Docs',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialBinding: AppBinding(),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const DocumentsScreen()),
        GetPage(name: '/document', page: () => const DocumentDetailScreen()),
      ],
    );
  }
}