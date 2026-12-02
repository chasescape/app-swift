import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/pages/module/service/module_service.dart';
import 'package:ttfluttersdk/route/route_name.dart';

class TemplateListController extends GetxController {
  final String categoryId;
  final String title;

  TemplateListController({
    required this.categoryId,
    this.title = '模板',
  });

  // 模板列表数据
  final moduleRecords = <ModuleRecord>[].obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  int _page = 1;
  static const _size = 10;

  @override
  void onInit() {
    super.onInit();
    loadFirstPage();
  }

  /// 加载第一页数据
  Future<void> loadFirstPage() async {
    _page = 1;
    hasMore.value = true;
    await _fetchPage();
  }

  /// 加载更多数据
  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    _page++;
    await _fetchPage();
  }

  /// 获取数据
  Future<void> _fetchPage() async {
    isLoading.value = true;
    try {
      final model = await ModuleService().getCategoryTemplateList(
        categoryIdStr: categoryId,
        pageNum: _page,
        pageSize: _size,
      );

      final list = model.records ?? [];
      if (_page == 1) {
        moduleRecords.assignAll(list);
      } else {
        moduleRecords.addAll(list);
      }
      hasMore.value = list.length == _size;
    } catch (e) {
      print('加载模板列表失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 点击模板项，跳转到详情页
  void onItemTap(int index) {
    if (index < 0 || index >= moduleRecords.length) return;


    print('🟢 [TemplateList] 跳转前 - 当前路由: ${Get.currentRoute}');
    print('🟢 [TemplateList] 跳转前 - 上一个路由: ${Get.previousRoute}');
    print('🟢 [TemplateList] 跳转前 - routing.current: ${Get.routing.current}');
    print('🟢 [TemplateList] 跳转前 - routing.previous: ${Get.routing.previous}');
    
    Get.toNamed(
      RouteName.moduleDetail,
      arguments: {
        "moduleIndex": index,
        "moduleRecords": moduleRecords.toList(),
      },
    );
  }
}

