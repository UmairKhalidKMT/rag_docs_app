import 'package:get/get.dart';
import 'package:rag_docs_app/controllers/documents_controller.dart';
import 'package:rag_docs_app/models/query_result.dart';
import 'package:rag_docs_app/repositories/rag_repository.dart';

class AskController extends GetxController {
  AskController(this._repository, this._documents);

  final RagRepository _repository;
  final DocumentsController _documents;

  final result = Rxn<QueryResult>();
  final isAsking = false.obs;
  final errorMessage = RxnString();
  final lastQuestion = ''.obs;

  late final Worker _documentWorker;

  @override
  void onInit() {
    super.onInit();
    // When another document is picked, clear the previous answer.
    _documentWorker = ever(_documents.selected, (_) => reset());
  }

  @override
  void onClose() {
    _documentWorker.dispose();
    super.onClose();
  }

  void reset() {
    result.value = null;
    errorMessage.value = null;
    lastQuestion.value = '';
  }

  Future<void> ask(String rawQuestion) async {
    final document = _documents.selected.value;
    final question = rawQuestion.trim();
    if (document == null || question.isEmpty || isAsking.value) return;

    isAsking.value = true;
    errorMessage.value = null;
    result.value = null;
    lastQuestion.value = question;
    try {
      result.value = await _repository.ask(
        question: question,
        filename: document.filename,
      );
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unexpected response from the server.';
    } finally {
      isAsking.value = false;
    }
  }
}