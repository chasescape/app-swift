import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class TestDialog {
  show(Uint8List data) async {
    Get.dialog(
      TestDialogWidget(data: data,),
      barrierColor: Colors.black.withOpacity(0.75),
      useSafeArea: false,
      barrierDismissible: false,
    );
  }
}

class TestDialogWidget extends StatelessWidget {
  const TestDialogWidget({super.key, this.data});

  final Uint8List? data;


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        Get.back();
      },
      child: Image.memory(data!));
  }
}