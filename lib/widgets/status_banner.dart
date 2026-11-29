import 'package:flutter/material.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';

enum BannerKind { abstained, degraded, error }

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.kind, required this.message});

  final BannerKind kind;
  final String message;

  @override
  Widget build(BuildContext context) {
    final (icon, title, color, tint) = switch (kind) {
      BannerKind.abstained => (
          Icons.search_off_rounded,
          'No answer found in this document',
          AppColors.warning,
          AppColors.warningTint,
        ),
      BannerKind.degraded => (
          Icons.cloud_off_rounded,
          'Answer generation is unavailable',
          AppColors.warning,
          AppColors.warningTint,
        ),
      BannerKind.error => (
          Icons.error_outline_rounded,
          'Something went wrong',
          AppColors.danger,
          AppColors.dangerTint,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}