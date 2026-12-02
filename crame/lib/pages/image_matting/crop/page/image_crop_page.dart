import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/pages/image_matting/crop/controller/image_crop_controller.dart';

class ImageCropPage extends GetView<ImageCropController> {
  const ImageCropPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部返回按钮
            _buildTopBar(),
            // 图片和裁剪区域
            Expanded(child: _buildCropArea()),
            // 底部继续按钮
            _buildBottomButton(),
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

  /// 裁剪区域
  Widget _buildCropArea() {
    final repaintBoundaryKey = GlobalKey();
    final displayImageRect = Rx<Rect>(Rect.zero);

    return LayoutBuilder(
      builder: (context, constraints) {
        final containerSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          children: [
            // 图片
            Center(
              child: RepaintBoundary(
                key: repaintBoundaryKey,
                child: controller.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: controller.imageUrl,
                        fit: BoxFit.contain,
                        imageBuilder: (context, imageProvider) {
                          return LayoutBuilder(
                            builder: (context, imgConstraints) {
                              // 计算图片实际显示区域
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                final renderBox =
                                    context.findRenderObject() as RenderBox?;
                                if (renderBox != null) {
                                  final size = renderBox.size;
                                  final position =
                                      renderBox.localToGlobal(Offset.zero);
                                  displayImageRect.value = Rect.fromLTWH(
                                    position.dx,
                                    position.dy,
                                    size.width,
                                    size.height,
                                  );

                                  // 初始化裁剪框
                                  if (controller.cropRect.value == Rect.zero) {
                                    controller.initCropRect(containerSize, size);
                                  }
                                }
                              });

                              return Image(
                                image: imageProvider,
                                fit: BoxFit.contain,
                              );
                            },
                          );
                        },
                        placeholder: (context, url) => Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                        errorWidget: (context, url, error) => Center(
                          child:
                              Icon(Icons.error, color: Colors.white, size: 48),
                        ),
                      )
                    : Image.asset(
                        controller.imageUrl,
                        fit: BoxFit.contain,
                      ),
              ),
            ),

            // 遮罩层和裁剪框
            Obx(() {
              if (controller.cropRect.value == Rect.zero) {
                return SizedBox.shrink();
              }

              return CustomPaint(
                size: containerSize,
                painter: CropOverlayPainter(
                  cropRect: controller.cropRect.value,
                ),
              );
            }),

            // 裁剪框交互层
            Obx(() {
              if (controller.cropRect.value == Rect.zero) {
                return SizedBox.shrink();
              }

              final rect = controller.cropRect.value;

              return Stack(
                children: [
                  // 可拖动的裁剪框
                  Positioned(
                    left: rect.left,
                    top: rect.top,
                    width: rect.width,
                    height: rect.height,
                    child: GestureDetector(
                      onPanStart: (details) =>
                          controller.startDrag(details.globalPosition),
                      onPanUpdate: (details) =>
                          controller.updateDrag(details.globalPosition),
                      onPanEnd: (_) => controller.endDrag(),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  // 右下角缩放手柄
                  Positioned(
                    left: rect.right - 20,
                    top: rect.bottom - 20,
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onPanStart: (details) =>
                          controller.startResize(details.globalPosition),
                      onPanUpdate: (details) =>
                          controller.updateResize(details.globalPosition),
                      onPanEnd: (_) => controller.endResize(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.open_in_full,
                          size: 20,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),

                  // 四个角的装饰
                  ..._buildCornerDecorations(rect),
                ],
              );
            }),

            // 继续按钮回调需要传递参数
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildContinueButton(repaintBoundaryKey, displayImageRect),
            ),
          ],
        );
      },
    );
  }

  /// 角落装饰
  List<Widget> _buildCornerDecorations(Rect rect) {
    const cornerSize = 20.0;
    const cornerWidth = 3.0;
    final cornerColor = Colors.white;

    return [
      // 左上角
      Positioned(
        left: rect.left - cornerWidth / 2,
        top: rect.top - cornerWidth / 2,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: cornerColor, width: cornerWidth),
              left: BorderSide(color: cornerColor, width: cornerWidth),
            ),
          ),
        ),
      ),
      // 右上角
      Positioned(
        left: rect.right - cornerSize + cornerWidth / 2,
        top: rect.top - cornerWidth / 2,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: cornerColor, width: cornerWidth),
              right: BorderSide(color: cornerColor, width: cornerWidth),
            ),
          ),
        ),
      ),
      // 左下角
      Positioned(
        left: rect.left - cornerWidth / 2,
        top: rect.bottom - cornerSize + cornerWidth / 2,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: cornerColor, width: cornerWidth),
              left: BorderSide(color: cornerColor, width: cornerWidth),
            ),
          ),
        ),
      ),
      // 右下角
      Positioned(
        left: rect.right - cornerSize + cornerWidth / 2,
        top: rect.bottom - cornerSize + cornerWidth / 2,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: cornerColor, width: cornerWidth),
              right: BorderSide(color: cornerColor, width: cornerWidth),
            ),
          ),
        ),
      ),
    ];
  }

  /// 继续按钮（用于传递参数）
  Widget _buildContinueButton(
    GlobalKey repaintBoundaryKey,
    Rx<Rect> displayImageRect,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: GestureDetector(
        onTap: () => controller.onContinueTap(
          repaintBoundaryKey,
          displayImageRect.value,
        ),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Color(0xFFFF728E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              '继续',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 底部按钮占位（实际按钮在Stack中）
  Widget _buildBottomButton() {
    return SizedBox(height: 0);
  }
}

/// 裁剪遮罩层绘制
class CropOverlayPainter extends CustomPainter {
  final Rect cropRect;

  CropOverlayPainter({required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // 绘制四个遮罩区域
    // 上方
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, cropRect.top),
      paint,
    );
    // 下方
    canvas.drawRect(
      Rect.fromLTWH(0, cropRect.bottom, size.width, size.height - cropRect.bottom),
      paint,
    );
    // 左方
    canvas.drawRect(
      Rect.fromLTWH(0, cropRect.top, cropRect.left, cropRect.height),
      paint,
    );
    // 右方
    canvas.drawRect(
      Rect.fromLTWH(
          cropRect.right, cropRect.top, size.width - cropRect.right, cropRect.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect;
  }
}

