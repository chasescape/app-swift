import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/guide_entry/controller/ml_copy_controller.dart';

class MlCopy extends GetView<MlCopyController> {

  MlCopyController ctx = Get.put(MlCopyController());

  @override
  Widget build(BuildContext context) {

    return Scaffold(

    body: SafeArea(
      top: false,
      bottom: false,
      left: false,
      right: false,
      child: Image.asset('assets/entry/lac1.png', fit: BoxFit.cover))
    );
  }
}