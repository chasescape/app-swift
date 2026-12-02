import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/face_control/controller/face_contro_page_controller.dart';
import 'package:ttfluttersdk/pages/face_control/view/face_bo_widget.dart';
import 'package:ttfluttersdk/pages/face_control/view/face_content_widget.dart';

class FaceControPage extends GetView<FaceControPageController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),

      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            SizedBox(height: 13),
            FaceContentWidget(),
            FaceBoWidget(),
            // Flexible(
            //   child: ,
            // ),
          ],
        ),
      ),
    );
  }

  AppBar appBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Text('', style: TextStyle(color: Colors.black)),
      leading: IconButton(
        onPressed: controller.onBackTap,
        icon: Image.asset(
          'assets/control/c_back.png',
          width: 40.w,
          height: 40.w,
        ),
      ),
      actions: [
        Obx(
          () => Opacity(
            opacity: controller.topImgeUrl.value.isNotEmpty ? 1.0 : 0.6,
            child: IconButton(
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              onPressed: () {
                if (controller.topImgeUrl.value.isNotEmpty) {
                  controller.onSaveTap();
                } else {
                  EasyLoading.showToast('请先处理图片');
                }
              },
              icon: Image.asset('assets/control/c_save.png'),
            ),
          ),
        ),
      ],
    );
  }
}
