import 'package:flutter/material.dart';

/// 自定义滑块组件
/// 不耦合业务逻辑，可在任何模块复用
class CustomSlider extends StatefulWidget {
  /// 初始进度值 (0-100)
  final double initialValue;

  /// 进度变化回调
  final ValueChanged<double>? onChanged;

  /// 进度拖动结束回调
  final ValueChanged<double>? onChangeEnd;

  /// 轨道高度
  final double trackHeight;

  /// 滑块大小
  final double thumbSize;

  /// 进度条颜色
  final Color activeColor;

  /// 轨道背景颜色
  final Color inactiveColor;

  /// 滑块颜色
  final Color thumbColor;

  /// 是否显示进度条
  final bool showProgressBar;

  const CustomSlider({
    Key? key,
    this.initialValue = 0,
    this.onChanged,
    this.onChangeEnd,
    this.trackHeight = 32.0,
    this.thumbSize = 24.0,
    this.activeColor = const Color(0xFFFF728E),
    this.inactiveColor = const Color(0xFFF0F0F0),
    this.thumbColor = Colors.white,
    this.showProgressBar = true,
  }) : super(key: key);

  @override
  State<CustomSlider> createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider> {
  late double _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.initialValue.clamp(0.0, 100.0);
  }

  @override
  void didUpdateWidget(CustomSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _progress = widget.initialValue.clamp(0.0, 100.0);
    }
  }

  void _updateProgress(double localX, double trackWidth) {
    final newPosition = localX - widget.thumbSize / 2;
    final clampedPosition = newPosition.clamp(0.0, trackWidth - widget.thumbSize);
    final newProgress = (clampedPosition / (trackWidth - widget.thumbSize)) * 100;
    
    setState(() {
      _progress = newProgress;
    });
    
    widget.onChanged?.call(newProgress);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        final progress = _progress / 100;
        final thumbPosition = progress * (trackWidth - widget.thumbSize);

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            _updateProgress(details.localPosition.dx, trackWidth);
          },
          onHorizontalDragEnd: (details) {
            widget.onChangeEnd?.call(_progress);
          },
          onTapDown: (details) {
            _updateProgress(details.localPosition.dx, trackWidth);
          },
          onTapUp: (details) {
            widget.onChangeEnd?.call(_progress);
          },
          child: Container(
            height: widget.trackHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.inactiveColor,
              borderRadius: BorderRadius.circular(widget.trackHeight / 2),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 进度条
                if (widget.showProgressBar)
                  Positioned(
                    left: 4,
                    child: Container(
                      width: (thumbPosition + widget.thumbSize / 2 - 4).clamp(0.0, trackWidth),
                      height: widget.thumbSize,
                      decoration: BoxDecoration(
                        color: widget.activeColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(widget.thumbSize / 2),
                          bottomLeft: Radius.circular(widget.thumbSize / 2),
                        ),
                      ),
                    ),
                  ),
                // 滑块
                Positioned(
                  left: thumbPosition,
                  child: Container(
                    width: widget.thumbSize,
                    height: widget.thumbSize,
                    decoration: BoxDecoration(
                      color: widget.thumbColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

