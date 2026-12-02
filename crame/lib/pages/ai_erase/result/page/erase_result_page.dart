import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/ai_erase/result/controller/erase_result_controller.dart';

class EraseResultPage extends GetView<EraseResultController> {
  const EraseResultPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          bottom: false,
          top: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  child: Image.asset(
                    'assets/control/c_tt_back.png',
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              _buildContent(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      children: [
        /// 顶部安全区高度
        SizedBox(height: MediaQuery.of(context).padding.top),
        // 顶部返回按钮
        _buildTopBar(),
        // 成功提示
        _buildSuccessTip(),
        SizedBox(height: 24),
        // 图片区域
        Expanded(child: _buildImageArea()),
        // 底部按钮
        _buildBottomButton(),
      ],
    );
  }

  /// 顶部返回按钮
  Widget _buildTopBar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: controller.onCloseTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.close, size: 20, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  /// 成功提示
  Widget _buildSuccessTip() {
    return Container(
      width: 229 + 32,
      height: 114,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 7,
            right: 7,
            child: Image.asset('assets/control/c_flow.png', fit: BoxFit.fitWidth),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset('assets/control/c_flow_text.png', fit: BoxFit.fitWidth),
          ),
        ],
      ),
    );
  }

  /// 图片区域
  Widget _buildImageArea() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 24),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // 图片
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Obx(() {
                final showOriginal = controller.isComparing.value;
                final imageUrl = showOriginal
                    ? controller.originalPhoto
                    : controller.resultPhoto;

                if (imageUrl.startsWith('http')) {
                  return CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[200],
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: Icon(Icons.error),
                    ),
                  );
                } else if (File(imageUrl).existsSync()) {
                  return Image.file(
                    File(imageUrl),
                    fit: BoxFit.contain,
                  );
                } else {
                  return Image.asset(
                    'assets/images/banner1.png',
                    fit: BoxFit.contain,
                  );
                }
              }),
            ),
          ),
          // 对比按钮
          Positioned(
            right: 8,
            bottom: 8,
            width: 48,
            height: 57,
            child: GestureDetector(
              onLongPressStart: (_) => controller.startCompare(),
              onLongPressEnd: (_) => controller.endCompare(),
              child: Container(
                child: Image.asset('assets/control/c_bi.png', fit: BoxFit.fitWidth),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 底部按钮
  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: GestureDetector(
        onTap: controller.savePhoto,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Color(0xFFFF728E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.download, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                '保存照片',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

