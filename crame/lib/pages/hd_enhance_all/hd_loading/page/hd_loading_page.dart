import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_loading/controller/hd_loading_controller.dart';

class HdLoadingPage extends GetView<HdLoadingController> {
  const HdLoadingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // 顶部返回按钮
            _buildTopBar(),
            // 中间图片区域
            Expanded(child: _buildImageArea()),
            // 底部加载提示
            _buildLoadingTip(),
            SizedBox(height: 60),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 中间图片区域
  Widget _buildImageArea() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: controller.imagePath.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: controller.imagePath,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: Icon(Icons.error),
                  ),
                )
              : Image.asset(
                  'assets/images/banner1.png',
                  fit: BoxFit.contain,
                ),
        ),
      ),
    );
  }

  /// 底部加载提示
  Widget _buildLoadingTip() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF728E)),
            ),
          ),
          SizedBox(width: 12),
          Text(
            '照片处理中，请稍候',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

