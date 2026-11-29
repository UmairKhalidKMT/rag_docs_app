import 'package:get/get.dart';
import 'package:rag_docs_app/controllers/ask_controller.dart';
import 'package:rag_docs_app/controllers/documents_controller.dart';
import 'package:rag_docs_app/repositories/rag_repository.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<RagRepository>(RagRepository(), permanent: true);
    Get.put<DocumentsController>(
      DocumentsController(Get.find<RagRepository>()),
      permanent: true,
    );
    Get.lazyPut<AskController>(
      () => AskController(Get.find<RagRepository>(), Get.find<DocumentsController>()),
      fenix: true,
    );
  }
}