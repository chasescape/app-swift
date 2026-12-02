import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/matting/controller/image_matting_controller.dart';
import 'package:ttfluttersdk/util/colors_exten.dart';

class ImageMattingPage extends GetView<ImageMattingController> {
  const ImageMattingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        bottom: false,
        child: Obx(() => Stack(
              children: [
                Column(
                  children: [
                    // 顶部返回按钮
                    _buildTopBar(),
                    // 图片区域
                    Expanded(child: _buildImageArea()),

                    // 底部操作区域
                    _buildBottomArea(),
                  ],
                ),
      
              ],
            )),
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
              child: Icon(Icons.chevron_left, size: 28, color: Colors.black87),
            ),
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
      child: Stack(
        children: [
          // 图片显示
          Center(
            child: Obx(() {
              final showOriginal = controller.isComparing.value;
              final hasMattingDone = controller.hasMattingDone.value;
              final backgroundColor = controller.currentBackgroundColor;
              final aspectRatio = controller.selectedAspectRatio.value;

              // 确定显示的图片URL
              String imageUrl;
              if (showOriginal) {
                imageUrl = controller.originalPhoto;
              } else if (hasMattingDone) {
                imageUrl = controller.mattingPhoto;
              } else {
                imageUrl = controller.croppedPhoto.isNotEmpty
                    ? controller.croppedPhoto
                    : controller.originalPhoto;
              }

              return RepaintBoundary(
                key: controller.compositeKey,
                child: _buildCompositeImage(
                  imageUrl: imageUrl,
                  backgroundColor: backgroundColor,
                  aspectRatio: aspectRatio,
                  hasMattingDone: hasMattingDone,
                  showOriginal: showOriginal,
                ),
              );
            }),
          ),

          // 对比按钮
          Positioned(
            right: 8,
            bottom: 8,
            child: GestureDetector(
              onLongPressStart: (_) => controller.startCompare(),
              onLongPressEnd: (_) => controller.endCompare(),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.compare, size: 16, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      '对比',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建合成图片
  Widget _buildCompositeImage({
    required String imageUrl,
    required BackgroundColor backgroundColor,
    required AspectRatioType aspectRatio,
    required bool hasMattingDone,
    required bool showOriginal,
  }) {
    // 计算宽高比
    Widget imageWidget;

    if (aspectRatio.ratio != null && hasMattingDone && !showOriginal) {
      // 有指定比例时，使用固定比例容器
      imageWidget = AspectRatio(
        aspectRatio: aspectRatio.ratio!,
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor.isTransparent
                ? Colors.transparent
                : backgroundColor.color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              // 透明背景网格
              if (backgroundColor.isTransparent)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: TransparentGridPainter(),
                  ),
                ),
              // 抠图图片
              Center(
                child: _buildNetworkImage(imageUrl),
              ),
            ],
          ),
        ),
      );
    } else {
      // 原始比例
      imageWidget = Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: (hasMattingDone && !showOriginal)
              ? (backgroundColor.isTransparent
                  ? Colors.transparent
                  : backgroundColor.color)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // 透明背景网格
            if (hasMattingDone &&
                !showOriginal &&
                backgroundColor.isTransparent)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: TransparentGridPainter(),
                ),
              ),
            // 图片
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _buildNetworkImage(imageUrl),
            ),
          ],
        ),
      );
    }

    return imageWidget;
  }

  /// 构建网络图片
  Widget _buildNetworkImage(String imageUrl) {
    if (!imageUrl.startsWith('http')) {
      return Container(
        color: Colors.grey[200],
        child: Center(child: Icon(Icons.image, size: 48)),
      );
    }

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
  }

  /// 底部操作区域
  Widget _buildBottomArea() {
    final bottomPadding = MediaQuery.of(Get.context!).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(0, 16, 0, bottomPadding + 24),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.only(
        //   topLeft: Radius.circular(24),
        //   topRight: Radius.circular(24),
        // ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
                  _buildBackgroundPanel(),
          // 保存按钮
          GestureDetector(
            onTap: controller.savePhoto,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24),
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
        ],
      ),
    );
  }

  /// 背景设置面板
  Widget _buildBackgroundPanel() {
    final bottomPadding = MediaQuery.of(Get.context!).padding.bottom;
    // 底部区域高度：保存按钮(56) + 上下padding(16+24) + 底部安全区
    final bottomAreaHeight = 56 + 16 + 24 + bottomPadding;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 颜色选择
          _buildColorSection(),
          SizedBox(height: 24),
          // 尺寸选择
          _buildSizeSection(),
        ],
      ),
    );
  }

  /// 颜色选择区域
  Widget _buildColorSection() {
    var singleChildScrollView = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Obx(() => Row(
                children: List.generate(
                  controller.backgroundColors.length,
                  (index) {
                    final bgColor = controller.backgroundColors[index];
                    final isSelected =
                        controller.selectedColorIndex.value == index;

                    return GestureDetector(
                      onTap: () => controller.selectBackgroundColor(index),
                      child: Container(
                        width: 48,
                        height: 48,
                        margin: EdgeInsets.only(right: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bgColor.isTransparent
                              ? bgColor.color
                              : bgColor.color,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Color(0xFFFF728E)
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: bgColor.isTransparent
                            ? Container(
                              // margin: EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: bgColor.color,
                                borderRadius: BorderRadius.circular(12),
                              ),

                              child: Container(
                                width: double.infinity,
                                height: double.infinity,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  // color: Colors.red,
                                ),
                                child: CustomPaint(
                                    painter: TransparentGridPainter(cellSize: 8),
                                  ),
                              ),
                            )
                            : null,
                      ),
                    );
                  },
                ),
              )),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '颜色',
              style: TextStyle(
                fontSize: 14,
                color: ColorExten.fromHex("#220B0F").withOpacity(0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 12),
            Expanded(child: singleChildScrollView)
          ],
        ),
      ],
    );
  }

  /// 尺寸选择区域
  Widget _buildSizeSection() {
    var singleChildScrollView = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child:Row(
                children: controller.aspectRatios.map((ratio) {
                  final isSelected =
                      controller.selectedAspectRatio.value == ratio;

                  return GestureDetector(
                    onTap: () => controller.selectAspectRatio(ratio),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      margin: EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Color(0xFFFF728E)
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/home/${ratio.imageName}.png',
                            width: 48,
                            height: 48,
                          ),
                          // if (ratio == AspectRatioType.original)
                          //   Icon(
                          //     Icons.photo_size_select_actual,
                          //     size: 20,
                          //     color: isSelected
                          //         ? Color(0xFFFF728E)
                          //         : Color(0xFF5D4E4E),
                          //   )
                          // else
                          //   Container(
                          //     width: 24,
                          //     height: 24,
                          //     decoration: BoxDecoration(
                          //       border: Border.all(
                          //         color: isSelected
                          //             ? Color(0xFFFF728E)
                          //             : Color(0xFF5D4E4E),
                          //         width: 1.5,
                          //       ),
                          //       borderRadius: BorderRadius.circular(4),
                          //     ),
                          //   ),
                     
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '尺寸',
              style: TextStyle(
                fontSize: 14,
                color: ColorExten.fromHex("#220B0F").withOpacity(0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 12),
            Expanded(child: singleChildScrollView)
          ],
        ),
      ],
    );
  }
}

/// 透明背景网格绘制器
class TransparentGridPainter extends CustomPainter {
  final double cellSize;

  TransparentGridPainter({this.cellSize = 12});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLight = Paint()..color = Colors.grey[200]!;
    final paintDark = Paint()..color = Colors.grey[350]!;

    for (double y = 0; y < size.height; y += cellSize) {
      for (double x = 0; x < size.width; x += cellSize) {
        final isEven = ((x ~/ cellSize) + (y ~/ cellSize)) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, cellSize, cellSize),
          isEven ? paintLight : paintDark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

