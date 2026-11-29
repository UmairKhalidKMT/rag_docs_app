import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rag_docs_app/controllers/ask_controller.dart';
import 'package:rag_docs_app/core/theme/app_colors.dart';
import 'package:rag_docs_app/core/theme/app_theme.dart';
import 'package:rag_docs_app/widgets/answer_view.dart';
import 'package:rag_docs_app/widgets/panel.dart';
import 'package:rag_docs_app/widgets/status_banner.dart';

class AskPanel extends StatefulWidget {
  const AskPanel({super.key, required this.documentTitle});

  final String documentTitle;

  @override
  State<AskPanel> createState() => _AskPanelState();
}

class _AskPanelState extends State<AskPanel> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  late final AskController _ask = Get.find<AskController>();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    _ask.ask(_textController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Ask about this document', style: headingStyle(size: 18)),
          const SizedBox(height: 6),
          Text(
            'Answers use only the text of ${widget.documentTitle}.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            focusNode: _focusNode,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Type your question and press Enter',
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(() {
              final asking = _ask.isAsking.value;
              return FilledButton.icon(
                onPressed: asking ? null : _submit,
                icon: asking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded, size: 16),
                label: Text(asking ? 'Thinking…' : 'Ask'),
              );
            }),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Obx(() {
            if (_ask.isAsking.value) return const _Thinking();
            final error = _ask.errorMessage.value;
            if (error != null) {
              return StatusBanner(kind: BannerKind.error, message: error);
            }
            final result = _ask.result.value;
            if (result == null) return const _EmptyHint();
            return AnswerView(question: _ask.lastQuestion.value, result: result);
          }),
        ],
      ),
    );
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: 12),
        Text('Searching the document…', style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Ask a question to see the answer and the pages it came from.',
      style: TextStyle(color: AppColors.textMuted),
    );
  }
}