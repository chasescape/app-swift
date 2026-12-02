import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module/model/module_category_model.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/pages/module/service/module_service.dart';

class ModuleController extends GetxController {
  /* 分类 & 当前选中 */
  final categoryList = <CategoryList>[].obs;
  final selectedId = ''.obs;

  /* 列表 & 分页 - 保留用于兼容 */
  final moduleRecords = <ModuleRecord>[].obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  int _page = 1;
  static const _size = 10;

  final categoryCache = <String, List<ModuleRecord>>{}.obs; // 分类缓存
  final pageController = PageController();
  final ScrollController headerScrollController = ScrollController(); // Header 分类列表的滚动控制器
  
  /// 获取指定分类的记录（用于详情页）
  List<ModuleRecord> getCategoryRecords(String categoryId) {
    return categoryCache[categoryId] ?? [];
  }
  
  /// 更新分类缓存（供 ModuleCategoryPage 调用）
  void updateCategoryCache(String categoryId, List<ModuleRecord> records) {
    categoryCache[categoryId] = records;
    categoryCache.refresh();
  }
  
  /// 获取分类模板列表（供 ModuleCategoryPage 调用）
  Future<ModuleTemplateModel> getCategoryTemplateList({
    required String categoryIdStr,
    required int pageNum,
    required int pageSize,
  }) async {
    return await ModuleService().getCategoryTemplateList(
      categoryIdStr: categoryIdStr,
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }

  @override
  void onInit() async {
    super.onInit();
    await loadCategories();
    // 初始化时滚动到第一个分类
    if (categoryList.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollHeaderToIndex(0);
      });
    }
  }
  
  @override
  void onClose() {
    headerScrollController.dispose();
    pageController.dispose();
    super.onClose();
  }

  /* 拉分类 */
  Future<void> loadCategories() async {
    ModuleCategoryModel model = await ModuleService().getCategoryData();
    categoryList.assignAll(model.categoryList ?? []);
    if (model.categoryList != null && model.categoryList!.isNotEmpty) {
      selectedId.value = model.categoryList!.first.id.toString();
      await loadFirstPage(); // 默认拉第一页模板
    }
  }

  /* 切换分类 */
  Future<void> switchCategory(int idx) async {
    selectedId.value = categoryList[idx].id.toString();
    pageController.jumpToPage(idx);

    // 滚动 header 分类列表到选中项
    _scrollHeaderToIndex(idx);

    // 把对应缓存写进同一个 RxList
    final cached = categoryCache[selectedId.value] ?? [];
    moduleRecords.assignAll(cached);

    // 无缓存才拉网络
    if (cached.isEmpty) loadFirstPage();
  }

  /// 滚动 header 分类列表到指定索引
  void _scrollHeaderToIndex(int index) {
    if (!headerScrollController.hasClients || categoryList.isEmpty || index < 0 || index >= categoryList.length) return;
    
    // 延迟一下，确保布局已完成
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!headerScrollController.hasClients) return;
      
      // 使用 ScreenUtil 来获取准确的尺寸
      final itemPadding = 16.0.w; // padding horizontal
      final itemSpacing = 8.0.w; // margin between items
      final firstItemMargin = 16.0.w; // 第一个item的左边距
      
      // 估算每个 item 的宽度（根据文本长度动态计算）
      double targetOffset = 0.0;
      
      // 计算目标位置（选中项的左边缘位置）
      for (int i = 0; i < index; i++) {
        final category = categoryList[i];
        final text = category.name ?? '';
        // 估算文本宽度：每个字符约 7-8 像素（14sp 字体）
        final estimatedTextWidth = text.length * 7.5.w;
        final itemWidth = itemPadding * 2 + estimatedTextWidth;
        
        if (i == 0) {
          targetOffset += firstItemMargin + itemWidth;
        } else {
          targetOffset += itemSpacing + itemWidth;
        }
      }
      
      // 如果是第一个，加上左边距
      if (index == 0) {
        targetOffset = firstItemMargin;
      }
      
      // 计算当前选中项的宽度
      final currentCategory = categoryList[index];
      final currentText = currentCategory.name ?? '';
      final currentTextWidth = currentText.length * 7.5.w;
      final currentItemWidth = itemPadding * 2 + currentTextWidth;
      
      final scrollExtent = headerScrollController.position.maxScrollExtent;
      final viewportWidth = headerScrollController.position.viewportDimension;
      
      // 计算居中位置（选中项中心点 - 视口中心点）
      final itemCenter = targetOffset + (currentItemWidth / 2);
      final centerOffset = itemCenter - (viewportWidth / 2);
      
      // 限制在有效范围内
      final clampedOffset = centerOffset.clamp(0.0, scrollExtent);
      
      // 如果无法居中，至少确保选中项在可见区域内
      // 检查选中项是否完全在可见区域内
      final itemRight = targetOffset + currentItemWidth;
      final visibleRight = headerScrollController.position.pixels + viewportWidth;
      
      double finalOffset;
      if (clampedOffset == centerOffset) {
        // 可以居中
        finalOffset = clampedOffset;
      } else if (itemRight > visibleRight) {
        // 选中项在右侧被截断，滚动到右侧
        finalOffset = (itemRight - viewportWidth).clamp(0.0, scrollExtent);
      } else if (targetOffset < headerScrollController.position.pixels) {
        // 选中项在左侧被截断，滚动到左侧
        finalOffset = targetOffset.clamp(0.0, scrollExtent);
      } else {
        // 已经在可见区域内，使用居中位置
        finalOffset = clampedOffset;
      }
      
      headerScrollController.animateTo(
        finalOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  /* 第一页 / 下拉刷新 */
  Future<void> loadFirstPage() async {
    _page = 1;
    hasMore(true);
    await _fetchPage();
  }

  /* 滑到底加载更多 */
  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    _page++;
    await _fetchPage();
  }

  /* 统一拿模板数据 */
  Future<void> _fetchPage() async {
    isLoading(true);
    ModuleTemplateModel model = await ModuleService().getCategoryTemplateList(
      categoryIdStr: selectedId.value,
      pageNum: _page,
      pageSize: _size,
    );

    final list = model.records ?? [];
    var newRecordList = categoryCache[selectedId.value] ?? [];
    if (_page == 1) {
      newRecordList.assignAll(list);
    } else {
      newRecordList.addAll(list);
    }
    hasMore(list.length == _size);
    isLoading(false);
    categoryCache[selectedId.value] = newRecordList;
    categoryCache.refresh();
    moduleRecords.value = categoryCache[selectedId.value] ?? [];
  }

  loadAnyData() async {
    ModuleCategoryModel model = await ModuleService().getCategoryData();
    var categoriDAction = '';
    if (model.categoryList != null && model.categoryList!.isNotEmpty) {
      final item = model.categoryList!.first;
      categoriDAction = item.id.toString();
    }
    print("categoriDAction ====> ${categoriDAction}");

    ModuleTemplateModel temModel = await ModuleService()
        .getCategoryTemplateList(
          categoryIdStr: categoriDAction,
          pageNum: 1,
          pageSize: 20,
        );
    moduleRecords.value = temModel.records ?? [];
    print("moduleRecords.length ====> ${moduleRecords.length}");
  }
}
