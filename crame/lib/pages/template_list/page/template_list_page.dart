import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:ttfluttersdk/common_widget/ai_cache_image.dart';
import 'package:ttfluttersdk/pages/module/model/module_template_model.dart';
import 'package:ttfluttersdk/pages/template_list/controller/template_list_controller.dart';

class TemplateListPage extends StatelessWidget {
  final String categoryId;
  final String title;

  const TemplateListPage({
    super.key,
    required this.categoryId,
    this.title = '模板',
  });

  @override
  Widget build(BuildContext context) {
    // 创建Controller并传入参数
    final controller = Get.put(
      TemplateListController(categoryId: categoryId, title: title),
      tag: categoryId, // 使用categoryId作为tag，避免重复创建
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9F4F9),
      appBar: AppBar(
        title: Text(title, style: TextStyle(fontSize: 16.w, fontWeight: FontWeight.bold),),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (info) {
          if (info is ScrollEndNotification) {
            if (!controller.isLoading.value &&
                controller.hasMore.value &&
                info.metrics.pixels >= info.metrics.maxScrollExtent - 50) {
              controller.loadMore();
            }
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: controller.loadFirstPage,
          child: Obx(() {
            if (controller.moduleRecords.isEmpty && !controller.isLoading.value) {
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
                        item: controller.moduleRecords[i],
                        idx: i,
                        onTap: () => controller.onItemTap(i),
                      ),
                      childCount: controller.moduleRecords.length,
                    ),
                  ),
                ),
                if (controller.isLoading.value)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.w),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
                if (!controller.hasMore.value && controller.moduleRecords.isNotEmpty)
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
      ),
    );
  }
}

/// 单个模板项
class _ItemCell extends StatelessWidget {
  final ModuleRecord item;
  final int idx;
  final VoidCallback onTap;

  const _ItemCell({
    required this.item,
    required this.idx,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.w),
        child: Stack(
          fit: StackFit.expand,
          children: [
            /* 图片 */
            AICacheImage(
              cachedImageUrl: item.useLinkUrl,
              fit: BoxFit.cover,
              imageLoadingPlaceholder: (context, url) {
                return Container(
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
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

