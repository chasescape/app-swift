import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/custom_slider.dart';
import 'package:ttfluttersdk/pages/hd_enhance_all/hd_enhance/controller/hd_enhance_controller.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class HdEnhancePage extends GetView<HdEnhanceController> {
  const HdEnhancePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 顶部返回按钮
            _buildTopBar(),
            // 中间图片区域
            Expanded(child: _buildImageArea()),
            // 底部控制面板
            _buildBottomPanel(),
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

  /// 底部控制面板
  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 8, 20, 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Text(
            '照片高清化',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12),
          // 分辨率选择
          _buildResolutionSelector(),
          SizedBox(height: 20),
          // 清晰度滑块
          _buildSliderRow('清晰度', controller.clarity, controller.updateClarity),
          SizedBox(height: 16),
          // 饱和度滑块
          _buildSliderRow('饱和度', controller.saturation, controller.updateSaturation),
          SizedBox(height: 24),
          // 开始高清化按钮
          _buildStartButton(),
        ],
      ),
    );
  }

  /// 分辨率选择器
  Widget _buildResolutionSelector() {
    return Row(
      children: [
        Text(
          '分辨率',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: ColorExten.fromHex('#F7F8F9'),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Obx(() => Row(
              children: Resolution.values.map((resolution) {
                final isSelected = controller.selectedResolution.value == resolution;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.selectResolution(resolution),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: Colors.black.withOpacity(0.1), width: 0.5)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          resolution.displayName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? Color(0xFFFF728E) : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
          ),
        ),
      ],
    );
  }

  /// 滑块行
  Widget _buildSliderRow(String label, RxDouble value, Function(double) onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 50,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: CustomSlider(
            initialValue: value.value,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  /// 开始高清化按钮
  Widget _buildStartButton() {
    return Obx(() => GestureDetector(
      onTap: controller.isProcessing.value ? null : controller.startEnhance,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: ColorExten.fromHex('#FF728E'),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: controller.isProcessing.value
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  '开始高清化',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    ));
  }
}

