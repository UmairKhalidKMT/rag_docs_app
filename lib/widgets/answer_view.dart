import 'package:flutter/material.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';
import 'package:rag_docs_app/models/query_result.dart';
import 'package:rag_docs_app/widgets/source_chip.dart';
import 'package:rag_docs_app/widgets/status_banner.dart';

class AnswerView extends StatelessWidget {
  const AnswerView({super.key, required this.question, required this.result});

  final String question;
  final QueryResult result;

  @override
  Widget build(BuildContext context) {
    final pages = result.sources.map((s) => s.page).toSet().toList()..sort();
    final isOk = result.status == QueryStatus.ok;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Label('You asked'),
        SelectableText(
          question,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: 20),
        if (isOk) ...[
          const _Label('Answer'),
          SelectableText(
            result.answer ?? '',
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
        ],
        if (result.status == QueryStatus.abstained)
          const StatusBanner(
            kind: BannerKind.abstained,
            message:
                "The document doesn't seem to contain an answer to this question. Try rephrasing it, or ask about something the text covers.",
          ),
        if (result.status == QueryStatus.degraded)
          const StatusBanner(
            kind: BannerKind.degraded,
            message:
                'The language model is temporarily unavailable. These are the pages most relevant to your question.',
          ),
        if (pages.isNotEmpty) ...[
          const SizedBox(height: 18),
          _Label(isOk ? 'Retrieved from' : 'Most relevant pages'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final page in pages) SourceChip(page: page)],
          ),
        ],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}