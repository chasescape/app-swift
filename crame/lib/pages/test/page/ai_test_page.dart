import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/test/controller/ai_test_page_controller.dart';
import 'package:ttfluttersdk/pages/test/model/test_menu_item.dart';
import 'package:ttfluttersdk/util/msg/msg.dart';
import 'package:ttfluttersdk/util/store1/pre_tool.dart';

class AITestPage extends GetView<AITestPageController> {
  AITestPageController controller = Get.put(AITestPageController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TestPage')),
      body: SafeArea(
        child: ListView.builder(
          itemCount: controller.menuItems.length,
          itemBuilder: (context, index) {
            final item = controller.menuItems[index];
            if (item.type == TestMenuItemType.msgAreaEditor) {
              return Obx(
                () => Container(
                  child: Column(
                    children: [
                      Text(controller.allMessage.value),

                      // 输入框显示设备号
                      TextField(
                        controller: controller.devIDController,
                        decoration: InputDecoration(
                          hintText: '请输入设备号',
                          labelText: '设备号',
                        ),
                      ),

                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              await Msg.modifyDevID(
                                controller.devIDController.text,
                              );
                              controller.devIDController.text =
                                  await Msg.getDevID();
                            },
                            child: Text('修改设备号'),
                          ),

                          ElevatedButton(
                            onPressed: () async {
                              PreTool.setIsFirstLoadApplication(true);
                              await PreTool.cleanAll();
                              EasyLoading.showSuccess('清除缓存成功');
                            },
                            child: Text('清除引导页'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }

            return GestureDetector(
              onTap: () => controller.onMenuItemTap(item),
              child: Container(
                alignment: Alignment.center,
                width: double.infinity,
                height: 45,
                color: Colors.white,
                child: Text(item.title),
              ),
            );
          },
        ),
      ),
    );
  }
}
