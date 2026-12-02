import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ttfluttersdk/common_widget/custom_slider.dart';
import 'package:ttfluttersdk/pages/ai_erase/editor/controller/erase_editor_controller.dart';

class EraseEditorPage extends GetView<EraseEditorController> {
  const EraseEditorPage({Key? key}) : super(key: key);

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
            // 图片和绘制区域
            Expanded(child: _buildImageArea()),
            // 底部工具栏
            _buildBottomToolBar(),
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
              child: Icon(Icons.chevron_left, size: 28, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  /// 图片和绘制区域
  Widget _buildImageArea() {
    return Container(
      width: double.infinity,
      child: Stack(
        children: [
          // 图片、绘制层和手势层
          Center(
            child: RepaintBoundary(
              key: controller.compositeKey,
              child: Stack(
                children: [
                  // 原始图片
                  controller.imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: controller.imageUrl,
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
                  // 绘制层
                  Positioned.fill(
                    child: RepaintBoundary(
                      key: controller.drawAreaKey,
                      child: Obx(() {
                        // 触发依赖，确保列表长度变化时重绘
                        final _ = controller.drawPaths.length + controller.currentPoints.length;
                        // 使用 toList() 创建新的列表副本，确保响应式更新触发重绘
                        final paths = controller.drawPaths.toList();
                        final currentPoints = controller.currentPoints.toList();
                        return CustomPaint(
                          painter: ErasePainter(
                            paths: paths,
                            currentPoints: currentPoints,
                            currentStrokeWidth: controller.strokeWidth.value,
                            currentTool: controller.currentTool.value,
                          ),
                        );
                      }),
                    ),
                  ),
                  // 手势层（在图片内部，坐标系一致）
                  Positioned.fill(
                    child: GestureDetector(
                      onPanStart: (details) {
                        controller.hideTip();
                        controller.startDraw(details.localPosition);
                      },
                      onPanUpdate: (details) {
                        controller.updateDraw(details.localPosition);
                      },
                      onPanEnd: (_) {
                        controller.endDraw();
                      },
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                  // 触摸时显示笔触圆环（在图片内部）
                  Obx(() {
                    final touchPos = controller.currentTouchPosition.value;
                    if (touchPos != null && controller.isDrawing.value) {
                      return Positioned(
                        left: touchPos.dx - controller.strokeWidth.value / 2,
                        top: touchPos.dy - controller.strokeWidth.value / 2,
                        child: IgnorePointer(
                          child: Container(
                            width: controller.strokeWidth.value,
                            height: controller.strokeWidth.value,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return SizedBox.shrink();
                  }),
                ],
              ),
            ),
          ),

          // 调整slider时显示中间笔触大小指示器（在屏幕中央）
          Obx(() {
            if (controller.showStrokeSizeIndicator.value) {
              return Center(
                child: IgnorePointer(
                  child: Container(
                    width: controller.strokeWidth.value,
                    height: controller.strokeWidth.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      color: Color(0xFFFF728E).withOpacity(0.3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SizedBox.shrink();
          }),

          // 提示气泡
          Obx(() {
            if (controller.showTip.value) {
              return Positioned(
                bottom: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Color(0xFF333333),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '涂抹选中需要修复的区域',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        GestureDetector(
                          onTap: controller.hideTip,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '我知道了',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  /// 底部工具栏
  Widget _buildBottomToolBar() {
    final bottomPadding = MediaQuery.of(Get.context!).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding + 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 模式切换
          _buildModeSwitch(),
          SizedBox(height: 16),
          // 工具栏
          _buildToolBar(),
          SizedBox(height: 16),
          // 笔触宽度滑块
          _buildStrokeSlider(),
          SizedBox(height: 20),
          // 开始修复按钮
          _buildRepairButton(),
        ],
      ),
    );
  }

  /// 模式切换
  Widget _buildModeSwitch() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Obx(() => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildModeButton(
                icon: Icons.auto_awesome,
                label: 'Ai',
                isSelected: controller.currentMode.value == EraseMode.ai,
                onTap: () => controller.switchMode(EraseMode.ai),
              ),
              _buildModeButton(
                icon: null,
                label: '手动',
                isSelected: controller.currentMode.value == EraseMode.manual,
                onTap: () => controller.switchMode(EraseMode.manual),
              ),
            ],
          )),
    );
  }

  /// 模式按钮
  Widget _buildModeButton({
    IconData? icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected ? Color(0xFFFF728E) : Color(0xFF999999),
              ),
              SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? Color(0xFFFF728E) : Color(0xFF999999),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 工具栏
  Widget _buildToolBar() {
    return Obx(() {
      // 监听 drawPaths 和 undonePaths 的变化来刷新按钮状态
      // ignore: unused_local_variable
      final pathsLength = controller.drawPaths.length + controller.undonePaths.length;
            final hasDrawing = controller.drawPaths.isNotEmpty;


      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 画笔和橡皮擦
          Row(
            children: [
              _buildToolButton(
                unSelectedImageName: 'assets/home/ai_1_u.png',
                selectedImageName: 'assets/home/ai_1.png',
                isSelected:
                    controller.currentTool.value == DrawToolType.brush,
                onTap: () => controller.switchTool(DrawToolType.brush),
              ),
              SizedBox(width: 16),
              _buildToolButton(
                unSelectedImageName: 'assets/home/ai_2_u.png',
                selectedImageName: 'assets/home/ai_2.png',
                isSelected:
                    controller.currentTool.value == DrawToolType.eraser,
                onTap: () => controller.switchTool(DrawToolType.eraser),
              ),
            ],
          ),
          // 清除、撤销和重做
          Row(
            children: [
              // 撤销按钮
              _buildActionButton(
                icon: controller.canUndo ? 'assets/home/ai_left.png' : 'assets/images/o_left.png',
                enabled: controller.canUndo,
                onTap: controller.undo,
              ),
              SizedBox(width: 8),
              // 重做按钮
              _buildActionButton(
                icon: controller.canRedo ? 'assets/home/ai_right.png' : 'assets/images/o_right.png',
                enabled: controller.canRedo,
                onTap: controller.redo,
              ),
            ],
          ),
        ],
      );
    });
  }

  /// 工具按钮
  Widget _buildToolButton({
    // required IconData icon,
    required String unSelectedImageName,
    required String selectedImageName,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        child: Image.asset(
          isSelected ? selectedImageName : unSelectedImageName,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  /// 操作按钮
  Widget _buildActionButton({
    required String icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 48,
        height: 48,
        child: Image.asset(icon, fit: BoxFit.cover),
      ),
    );
  }

  /// 笔触宽度滑块
  Widget _buildStrokeSlider() {
    return Obx(() => CustomSlider(
          initialValue: controller.strokeWidth.value,
          onChanged: controller.updateStrokeWidth,
          trackHeight: 32,
          thumbSize: 24,
          activeColor: Color(0xFFFF728E),
          inactiveColor: Color(0xFFF0F0F0),
        ));
  }

  /// 开始修复按钮
  Widget _buildRepairButton() {
    return Obx(() {
      // 监听 drawPaths 变化
      final hasDrawing = controller.drawPaths.isNotEmpty;

      return GestureDetector(
        onTap: hasDrawing ? controller.startRepair : null,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: hasDrawing ? Color(0xFFFF728E) : Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              '开始修复',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// 擦除绘制器
class ErasePainter extends CustomPainter {
  final List<DrawPath> paths;
  final List<Offset> currentPoints;
  final double currentStrokeWidth;
  final DrawToolType currentTool;

  ErasePainter({
    required this.paths,
    required this.currentPoints,
    required this.currentStrokeWidth,
    required this.currentTool,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 使用saveLayer创建独立图层，这样橡皮擦只会清除涂抹层，不影响底层图片
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    // 绘制已保存的路径
    for (final path in paths) {
      _drawPath(canvas, path.points, path.strokeWidth, path.toolType);
    }

    // 绘制当前正在绘制的路径
    if (currentPoints.isNotEmpty) {
      _drawPath(canvas, currentPoints, currentStrokeWidth, currentTool);
    }

    canvas.restore();
  }

  void _drawPath(
    Canvas canvas,
    List<Offset> points,
    double strokeWidth,
    DrawToolType toolType,
  ) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (toolType == DrawToolType.brush) {
      // 画笔：粉色半透明
      paint.color = Color(0xFFFF728E).withOpacity(0.5);
    } else {
      // 橡皮擦：清除涂抹层的内容
      paint.blendMode = BlendMode.clear;
    }

    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ErasePainter oldDelegate) {
    return true;
  }
}


