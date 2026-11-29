import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rag_docs_app/controllers/documents_controller.dart';
import 'package:rag_docs_app/core/config/api_config.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';
import 'package:rag_docs_app/core/theme/app_theme.dart';
import 'package:rag_docs_app/models/document_item.dart';
import 'package:rag_docs_app/widgets/document_tile.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  void _open(DocumentsController controller, DocumentItem doc) {
    controller.select(doc);
    Get.toNamed('/document');
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DocumentsController>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Documents', style: headingStyle(size: 28)),
                            const SizedBox(height: 6),
                            const Text(
                              'Pick an indexed document and ask it questions.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: () => controller.load(),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value && controller.documents.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final error = controller.errorMessage.value;
                      if (error != null) {
                        return _ErrorState(message: error, onRetry: controller.load);
                      }
                      final items = controller.documents.toList();
                      if (items.isEmpty) return const _EmptyState();
                      return ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, S) => const SizedBox(height: 12),
                        itemBuilder: (_, index) => DocumentTile(
                          doc: items[index],
                          onTap: () => _open(controller, items[index]),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'API: ${ApiConfig.baseUrl}',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => onRetry(), child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No documents are indexed yet.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}