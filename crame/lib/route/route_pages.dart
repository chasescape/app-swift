import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/page/entry_init_page.dart';
import 'package:ttfluttersdk/pages/guide_entry/page/ml_copy.dart';
import 'package:ttfluttersdk/pages/history_record/binding/history_record_binding.dart';
import 'package:ttfluttersdk/pages/history_record/page/history_record.dart';
import 'package:ttfluttersdk/pages/home/page/home_page.dart';
import 'package:ttfluttersdk/pages/home/page/wechat_beauty_guide_page.dart';
import 'package:ttfluttersdk/pages/login_page/binding/login_page_binding.dart';
import 'package:ttfluttersdk/pages/login_page/page/login_page.dart';
import 'package:ttfluttersdk/pages/mine/bind/home_person_bind.dart';
import 'package:ttfluttersdk/pages/mine/bind/mine_webview_bind.dart';
import 'package:ttfluttersdk/pages/mine/page/mine_person_page.dart';
import 'package:ttfluttersdk/pages/mine/page/mine_webview_page.dart';
import 'package:ttfluttersdk/pages/module/binding/module_binding.dart';
import 'package:ttfluttersdk/pages/module/page/module_page.dart';
import 'package:ttfluttersdk/pages/sub/pages/ai_pay_page.dart';
import 'package:ttfluttersdk/pages/sub/pages/ai_sub_page_b.dart';
import 'package:ttfluttersdk/pages/sub/pages/ai_sub_page_a.dart';
import 'package:ttfluttersdk/pages/sub/binding/ai_pay_page_binding.dart';
import 'package:ttfluttersdk/pages/sub/binding/ai_sub_page_binding.dart';
import 'package:ttfluttersdk/pages/module_detail/binding/module_detail_binding.dart';
import 'package:ttfluttersdk/pages/merge_result_page/binding/merge_result_page_binding.dart';
import 'package:ttfluttersdk/pages/merge_result_page/page/merge_result_page.dart';
import 'package:ttfluttersdk/pages/module_detail/page/module_detail_page.dart';
import 'package:ttfluttersdk/route/route_bind.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/main.dart';
import 'package:ttfluttersdk/pages/tab_main/page/tab_main_page.dart';
import 'package:ttfluttersdk/pages/tab_main/binding/tab_main_binding.dart';
import 'package:ttfluttersdk/pages/face_control/page/face_contro_page.dart';
import 'package:ttfluttersdk/pages/face_control/bind/face_contro_bind.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_enhance/page/hd_enhance_page.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_enhance/bind/hd_enhance_bind.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_loading/page/hd_loading_page.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_loading/bind/hd_loading_bind.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_result/page/hd_result_page.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_result/bind/hd_result_bind.dart';
// 抠图相关页面
import 'package:ttfluttersdk/pages/image_matting/crop/page/image_crop_page.dart';
import 'package:ttfluttersdk/pages/image_matting/crop/binding/image_crop_binding.dart';
import 'package:ttfluttersdk/pages/image_matting/loading/page/matting_loading_page.dart';
import 'package:ttfluttersdk/pages/image_matting/loading/binding/matting_loading_binding.dart';
import 'package:ttfluttersdk/pages/image_matting/matting/page/image_matting_page.dart';
import 'package:ttfluttersdk/pages/image_matting/matting/binding/image_matting_binding.dart';
// AI擦除相关页面
import 'package:ttfluttersdk/pages/ai_erase/guide/page/erase_guide_page.dart';
import 'package:ttfluttersdk/pages/ai_erase/guide/binding/erase_guide_binding.dart';
import 'package:ttfluttersdk/pages/ai_erase/editor/page/erase_editor_page.dart';
import 'package:ttfluttersdk/pages/ai_erase/editor/binding/erase_editor_binding.dart';
import 'package:ttfluttersdk/pages/ai_erase/loading/page/erase_loading_page.dart';
import 'package:ttfluttersdk/pages/ai_erase/loading/binding/erase_loading_binding.dart';
import 'package:ttfluttersdk/pages/ai_erase/result/page/erase_result_page.dart';
import 'package:ttfluttersdk/pages/ai_erase/result/binding/erase_result_binding.dart';
// 通用模板列表页面
import 'package:ttfluttersdk/pages/template_list/page/template_list_page.dart';

class RoutePages {
  static final List<GetPage> pages = [
    GetPage(
      name: RouteName.home,
      page: () => const MyHomePage(title: 'Flutter Demo Home Page'),
    ),
    GetPage(name: RouteName.homePage, page: () => HomePage()),
    GetPage(
      name: RouteName.wechatBeautyGuide,
      page: () => const WechatBeautyGuidePage(),
    ),
    GetPage(
      name: RouteName.tabMain,
      page: () => const TabMainPage(),
      binding: TabMainBinding(),
    ),
    GetPage(
      name: RouteName.entryInit,
      page: () => EntryInitPage(),
      binding: EntryInitBinding(),
    ),
    GetPage(
      name: RouteName.faceControlPage,
      page: () => FaceControPage(),
      binding: FaceControPageBinding(),
    ),
    GetPage(
      name: RouteName.minePersonPage,
      page: () => MinePersonPage(),
      binding: HomePersonBind(),
    ),
    GetPage(
      name: RouteName.mineWebViewPage,
      page: () => const MineWebViewPage(),
      binding: MineWebViewBind(),
    ),
    GetPage(
      name: RouteName.module,
      page: () => ModulePage(),
      binding: ModuleBinding(),
    ),

    GetPage(
      name: RouteName.aiSubPageB,
      page: () => AiSubPageB(),
      binding: AiSubPageBinding(),
    ),
    GetPage(
      name: RouteName.aiSubPageA,
      page: () => AiSubPageA(),
      binding: AiSubPageBinding(),
    ),
    GetPage(
      name: RouteName.aiPayPage,
      page: () => AiPayPage(),
      binding: AiPayPageBinding(),
    ),
    GetPage(
      name: RouteName.moduleDetail,
      page: () => ModuleDetailPage(),
      binding: ModuleDetailBinding(),
    ),
    GetPage(
      name: RouteName.mergeResult,
      page: () => MergeResultPagePage(),
      binding: MergeResultPageBinding(),
    ),
    GetPage(
      name: RouteName.historyRecord,
      page: () => HistoryRecord(),
      binding: HistoryRecordBinding(),
    ),
    GetPage(
      name: RouteName.loginPage,
      page: () => LoginPage(),
      binding: LoginPageBinding(),
    ),
    GetPage(
      name: RouteName.hdEnhancePage,
      page: () => HdEnhancePage(),
      binding: HdEnhanceBinding(),
    ),
    GetPage(
      name: RouteName.hdLoadingPage,
      page: () => HdLoadingPage(),
      binding: HdLoadingBinding(),
    ),
    GetPage(
      name: RouteName.hdResultPage,
      page: () => HdResultPage(),
      binding: HdResultBinding(),
    ),
    // 抠图相关页面
    GetPage(
      name: RouteName.imageCropPage,
      page: () => ImageCropPage(),
      binding: ImageCropBinding(),
    ),
    GetPage(
      name: RouteName.mattingLoadingPage,
      page: () => MattingLoadingPage(),
      binding: MattingLoadingBinding(),
    ),
    GetPage(
      name: RouteName.imageMattingPage,
      page: () => ImageMattingPage(),
      binding: ImageMattingBinding(),
    ),
    // AI擦除相关页面
    GetPage(
      name: RouteName.eraseGuidePage,
      page: () => EraseGuidePage(),
      binding: EraseGuideBinding(),
    ),
    GetPage(
      name: RouteName.eraseEditorPage,
      page: () => EraseEditorPage(),
      binding: EraseEditorBinding(),
    ),
    GetPage(
      name: RouteName.eraseLoadingPage,
      page: () => EraseLoadingPage(),
      binding: EraseLoadingBinding(),
    ),
    GetPage(
      name: RouteName.eraseResultPage,
      page: () => EraseResultPage(),
      binding: EraseResultBinding(),
    ),
    // 通用模板列表页面
    GetPage(
      name: RouteName.templateListPage,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return TemplateListPage(
          categoryId: args?['categoryId'] ?? '',
          title: args?['title'] ?? '模板',
        );
      },
    ),
    GetPage(name: RouteName.mlCopy, page: () => MlCopy()),
  ];
}
