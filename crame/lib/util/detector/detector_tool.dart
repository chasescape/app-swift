import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class DetectorTool extends StatelessWidget {
  const DetectorTool({
    Key? key,
    required this.child,
    this.usedPageName = 'AIDetectror',
    this.widgetWillAppearCallBack,
    this.widgetWillDisAppearCallback,
    this.threshold = 1.0,
  }) : super(key: key);

  /// 子组件
  final Widget child;

  /// 页面标识
  final String usedPageName;

  /// 可见的阀值（百分比）
  /// 默认1.0
  final double threshold;

  /// 组件可见
  ///
  /// 通过调节visibilityThreshold来判断组件是否可见
  final Function? widgetWillAppearCallBack;

  /// 组件不可见
  ///
  final Function? widgetWillDisAppearCallback;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('$usedPageName-${hashCode.toString()}'),
      onVisibilityChanged: (VisibilityInfo visibilityInfo) async {
        String key = visibilityInfo.key.toString();
        key = key.replaceAll('[<\'', '').replaceAll('\'>]', '');
        // print(visibilityInfo.visibleFraction);
        if (visibilityInfo.visibleFraction >= threshold) {
          if (widgetWillAppearCallBack != null) {
            widgetWillAppearCallBack!();
          }
        } else if (visibilityInfo.visibleFraction <= 0.0) {
          if (widgetWillDisAppearCallback != null) {
            widgetWillDisAppearCallback!();
          }
        }
      },
      child: child,
    );
  }
}
