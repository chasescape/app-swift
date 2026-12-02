import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/loading/controller/matting_loading_controller.dart';

class MattingLoadingPage extends GetView<MattingLoadingController> {
  const MattingLoadingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部返回按钮
            _buildTopBar(),
            // 加载内容
            Expanded(child: _buildLoadingContent()),
          ],
        ),
      ),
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
            onTap: controller.onBackTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.chevron_left, size: 28, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  /// 加载内容
  Widget _buildLoadingContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 加载动画
          Container(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              color: Color(0xFFFF728E),
              strokeWidth: 4,
            ),
          ),
          SizedBox(height: 32),
          // 加载提示
          Text(
            '正在智能抠图...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '请稍候，AI正在处理您的图片',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

