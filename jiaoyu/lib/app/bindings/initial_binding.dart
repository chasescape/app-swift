import 'package:get/get.dart';

import '../controllers/wrong_book_controller.dart';
import '../controllers/question_repository.dart';
import '../controllers/admin_session_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(WrongBookController(), permanent: true);
    Get.put(QuestionRepository(), permanent: true);
    Get.put(AdminSessionController(), permanent: true);
  }
}
