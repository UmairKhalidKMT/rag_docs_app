import 'package:get/get.dart';
import 'package:rag_docs_app/models/document_item.dart';
import 'package:rag_docs_app/repositories/rag_repository.dart';

class DocumentsController extends GetxController {
  DocumentsController(this._repository);

  final RagRepository _repository;

  final documents = <DocumentItem>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final selected = Rxn<DocumentItem>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      documents.assignAll(await _repository.fetchDocuments());
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unexpected response from the server.';
    } finally {
      isLoading.value = false;
    }
  }

  void select(DocumentItem document) => selected.value = document;
}