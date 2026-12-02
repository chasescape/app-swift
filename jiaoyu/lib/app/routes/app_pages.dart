import 'package:get/get.dart';

import '../modules/auth/login_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/admin/question_admin_binding.dart';
import '../modules/admin/question_admin_view.dart';
import '../modules/admin/admin_guard.dart';
import '../modules/admin/admin_login_binding.dart';
import '../modules/admin/admin_login_view.dart';
import '../modules/home/shell_binding.dart';
import '../modules/home/shell_view.dart';
import '../modules/legal/legal_document_view.dart';
import '../modules/question_bank/question_bank_binding.dart';
import '../modules/question_bank/question_bank_view.dart';
import '../modules/profile/feedback_view.dart';
import '../modules/profile/about_view.dart';
import 'app_routes.dart';

class AppPages {
  const AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.shell,
      page: () => const ShellView(),
      binding: ShellBinding(),
    ),
    GetPage(
      name: AppRoutes.questionBank,
      page: () => const QuestionBankView(),
      binding: QuestionBankBinding(),
    ),
    GetPage(
      name: AppRoutes.adminLogin,
      page: () => const AdminLoginView(),
      binding: AdminLoginBinding(),
    ),
    GetPage(
      name: AppRoutes.questionAdmin,
      page: () => const QuestionAdminView(),
      binding: QuestionAdminBinding(),
      middlewares: [AdminGuard()],
    ),
    GetPage(
      name: AppRoutes.userAgreement,
      page: () =>
          const LegalDocumentView(type: LegalDocumentType.userAgreement),
    ),
    GetPage(
      name: AppRoutes.privacyPolicy,
      page: () =>
          const LegalDocumentView(type: LegalDocumentType.privacyPolicy),
    ),
    GetPage(name: AppRoutes.feedback, page: () => const FeedbackView()),
    GetPage(name: AppRoutes.about, page: () => const AboutView()),
  ];
}
