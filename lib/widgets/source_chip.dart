import 'package:flutter/material.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';

class SourceChip extends StatelessWidget {
  const SourceChip({super.key, required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.indigoTint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Page $page',
        style: const TextStyle(
          color: AppColors.indigoLight,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}