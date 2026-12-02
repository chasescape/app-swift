import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/route/route_name.dart';
import 'package:ttfluttersdk/util/blu_tool/process/trace_process.dart';
import 'package:ttfluttersdk/util/detector/detector_tool.dart';

/// 单个分类的页面，独立管理数据
class ModuleCategoryPage extends StatefulWidget {
  final String categoryId;
  final int categoryIndex;

  const ModuleCategoryPage({
    super.key,
    required this.categoryId,
    required this.categoryIndex,
  });

  @override
  State<ModuleCategoryPage> createState() => _ModuleCategoryPageState();
}

class _ModuleCategoryPageState extends State<ModuleCategoryPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.find<ModuleController>();

  // 当前页面的数据
  final _moduleRecords = <ModuleRecord>[].obs;
  final _isLoading = false.obs;
  final _hasMore = true.obs;
  int _page = 1;
  static const _size = 10;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 初始化时加载数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFirstPage();
    });
  }

  /// 加载第一页数据
  Future<void> _loadFirstPage() async {
    _page = 1;
    _hasMore.value = true;
    await _fetchPage();
  }

  /// 加载更多数据
  Future<void> _loadMore() async {
    if (_isLoading.value || !_hasMore.value) return;
    _page++;
    await _fetchPage();
  }

  /// 获取数据
  Future<void> _fetchPage() async {
    _isLoading.value = true;
    try {
      final model = await controller.getCategoryTemplateList(
        categoryIdStr: widget.categoryId,
        pageNum: _page,
        pageSize: _size,
      );

      final list = model.records ?? [];
      if (_page == 1) {
        _moduleRecords.assignAll(list);
      } else {
        _moduleRecords.addAll(list);
      }
      _hasMore.value = list.length == _size;

      // 同步数据到 controller 的缓存，供详情页使用
      controller.updateCategoryCache(
        widget.categoryId,
        _moduleRecords.toList(),
      );
    } catch (e) {
      print('加载数据失败: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (info) {
        if (info is ScrollEndNotification) {
          if (!_isLoading.value &&
              _hasMore.value &&
              info.metrics.pixels >= info.metrics.maxScrollExtent - 50) {
            _loadMore();
          }
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: _loadFirstPage,
        child: Obx(() {
          if (_moduleRecords.isEmpty && !_isLoading.value) {
            return const Center(child: Text('暂无模板'));
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8.w,
                    crossAxisSpacing: 8.w,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _ItemCell(
                      item: _moduleRecords[i],
                      idx: i,
                      allRecords: _moduleRecords.toList(),
                      categoryIndex: widget.categoryIndex,
                      controller: controller,
                    ),
                    childCount: _moduleRecords.length,
                  ),
                ),
              ),
              if (!_hasMore.value)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.w),
                    child: Center(
                      child: Text(
                        '已经到底啦~',
                        style: TextStyle(color: Colors.grey, fontSize: 14.w),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

/// 单个模板项
class _ItemCell extends StatelessWidget {
  final ModuleRecord item;
  final int idx;
  final List<ModuleRecord> allRecords;
  final int categoryIndex;
  final ModuleController controller;

  const _ItemCell({
    required this.item,
    required this.idx,
    required this.allRecords,
    required this.categoryIndex,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(
          RouteName.moduleDetail,
          arguments: {"moduleIndex": idx, "moduleRecords": allRecords},
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.w),
        child: Stack(
          fit: StackFit.expand,
          children: [
            /* 图片 */
            DetectorTool(
              widgetWillAppearCallBack: () {
                final name = controller.categoryList[categoryIndex].name;
                TraceProcess.temShowListTrace(item, name ?? '');
              },
              child: AICacheImage(
                cachedImageUrl: item.useLinkUrl,
                fit: BoxFit.cover,
                imageLoadingPlaceholder: (context, url) {
                  return Container(
                    decoration: BoxDecoration(
                      // borderRadius: BorderRadius.circular(14.w),
                      gradient: LinearGradient(
                        colors: [Colors.grey, Colors.white],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            /* 底部渐变容器 */
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [HexColor('#220B0F'), Colors.transparent],
                  ),
                ),
                child: Text(
                  item.templateName ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white, fontSize: 16.w),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
