import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';
import 'package:ttfluttersdk/pages/module/view/module_category_page.dart';

class ModuleListView extends StatelessWidget {
  const ModuleListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ModuleController>();
    
    return Obx(() {
      return PageView.builder(
        controller: controller.pageController,
        onPageChanged: (i) {
          controller.switchCategory(i);
        },
        itemCount: controller.categoryList.length,
        itemBuilder: (_, i) {
          final categoryId = controller.categoryList[i].id.toString();
          return ModuleCategoryPage(
            categoryId: categoryId,
            categoryIndex: i,
          );
        },
      );
    });
  }
}
