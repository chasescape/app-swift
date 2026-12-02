import 'package:image/image.dart' as img;

import '../config.dart';

String password = stringConfusePassword;

/// 图片融合
/// 融合点选择算法，第一个点和最后一个点必融合，其他根据密码偏移来确定
void doImageDrawPixel(img.Image image) {
  int drawCount = 0;
  int count = 0;
  final total = image.width * image.height;
  int step = getStep(total);
  // 第一个点必融合
  int needDrawCount = 0;
  int center = (total ~/ 2);
  int centerOffset = getPasswordTotalCodeUnit() % 5;
  // 特殊确定的点
  List<int> specialCountList = [
    0,
    center - centerOffset,
    center,
    center + centerOffset,
    (total-1),
  ];

  // 融合一个alpha为2 的白点，几乎透明
  // final maskColor = img.Color.fromRgba(0, 0, 0, 2);
  final maskColor = img.ColorRgba8(0, 0, 0, 2);
  // 测试 半透明红点
  // final maskColor = img.Color.fromRgba(255, 0, 0, 255);

  for (int x = 0; x < image.width; x++) {
    for (int y = 0; y < image.height; y++) {
       // 判断是否当前点为需要融合点, 选择的点或者最后一个点
       if (count == needDrawCount || specialCountList.contains(count)) {
         // alpha blending 融合
         // 修改图片算法, 相隔n（100）像素，跟一个几乎透明的点“alpha blending”（透明度混合）
         // 要实现将一个颜色 src (源颜色) alpha 混合到另一个颜色 dst (目标颜色) 上，
         // 可以通过一个函数来完成这个操作，返回混合后的新颜色。这个过程叫做“alpha blending”（透明度混合），
         // 其基本思想是根据源颜色的透明度来决定新颜色的计算方式。
         img.drawPixel(image, x, y, maskColor);

         // 标记已融合点
         drawCount ++;

         // 选出下一个需要融合的点
         needDrawCount = getDrawCount(
             count: count,
             drawCount: drawCount,
             step: step,
             total: total,
         );
         // print('needDrawCount=$needDrawCount');
       }

       count++;
    }
  }

  // if ((drawCount-2) < password.length) {
  //   print('doImageDrawPixel total=$total drawCount=$drawCount step=$step \n');
  // }

  // print('doImageDrawPixel total=$total drawCount=$drawCount step=$step');
}


int getPasswordTotalCodeUnit() {
  int total = 0;
  password.runes.map((codeUnit) {
    total += codeUnit;
  });
  return total;
}

// 获取需要融合的点
int getDrawCount({
  // 当前像素点位置
  required int count,
  // 已经融合点的数量
  required int drawCount,
  // 融合点步频
  required int step,
  // 总点数
  required int total,
}) {
  int shift = password.codeUnitAt(drawCount % password.length);
  // 保证小图能够画足够多的点数  密码的位移做降级
  if (total < 4000) {
    if (drawCount < password.length) {
      // 只取个位数
      shift %= 10;
    } else if (total < 400) {
      shift -= 70;
    } else if (total < 1000) {
      shift -= 90;
    }
  }
  return count + step + shift;
}


// 根据图片大小 获取融合点步频
int getStep(int total) {
  int step = 0;
  if (total < 4000) {
    // 超小图，基本首位两点
    // 基本不超过10个点
    step = 0;
  } else if (total < 10000) {
    // 千
    // 10个点
    // (密码数值起作用，基本小写字母，基本接近100)
    step = 100;
  } else {
    // 100个点
    step = (total / 100.0).toInt();
  }

  return step;
}