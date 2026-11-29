import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rag_docs_app/controllers/documents_controller.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';
import 'package:rag_docs_app/core/theme/app_theme.dart';
import 'package:rag_docs_app/models/document_item.dart';
import 'package:rag_docs_app/widgets/ask_panel.dart';
import 'package:rag_docs_app/widgets/panel.dart';

class DocumentDetailScreen extends StatelessWidget {
  const DocumentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The document is chosen before we navigate here, so a plain read is enough.
    final doc = Get.find<DocumentsController>().selected.value;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: doc == null ? const _NoDocument() : _Content(doc: doc),
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.doc});

  final DocumentItem doc;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back to documents',
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                doc.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: headingStyle(size: 22),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 320, child: _InfoPanel(doc: doc)),
                    const SizedBox(width: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        child: AskPanel(documentTitle: doc.title),
                      ),
                    ),
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(
                  children: [
                    _InfoPanel(doc: doc),
                    const SizedBox(height: 16),
                    AskPanel(documentTitle: doc.title),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.doc});

  final DocumentItem doc;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf_outlined, color: AppColors.indigoLight, size: 28),
          const SizedBox(height: 14),
          Text(doc.title, style: headingStyle(size: 18)),
          const SizedBox(height: 6),
          SelectableText(
            doc.filename,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 10),
          _StatRow(label: 'Chunks indexed', value: '${doc.chunks}'),
          _StatRow(label: 'Pages indexed', value: '${doc.indexedPages}'),
          const _StatRow(label: 'Search scope', value: 'This document only'),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NoDocument extends StatelessWidget {
  const _NoDocument();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'No document selected.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Get.offAllNamed('/'),
            child: const Text('Back to documents'),
          ),
        ],
      ),
    );
  }
}