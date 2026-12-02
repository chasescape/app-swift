import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/module/controller/module_controller.dart';
import 'package:ttfluttersdk/pages/module/view/module_header_view.dart';
import 'package:ttfluttersdk/pages/module/view/module_list_view.dart';

class ModulePage extends GetView<ModuleController> {
  const ModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeaderView(controller: controller),
            SizedBox(height: 16.w),
            Expanded(child: ModuleListView()),
          ],
        ),
      ),
    );
  }
}
