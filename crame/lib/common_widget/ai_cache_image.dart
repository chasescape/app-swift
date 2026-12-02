import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AICacheImage extends StatelessWidget {
  final String cachedImageUrl;
  final String? cacheKey;
  final PlaceholderWidgetBuilder? imageLoadingPlaceholder;
  final Duration imageFadeInDuration;
  final Duration? imageFadeOutDuration;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;

  const AICacheImage({
    super.key,
    required this.cachedImageUrl,
    this.cacheKey,
    this.imageLoadingPlaceholder,
    this.imageFadeInDuration = Duration.zero,
    this.imageFadeOutDuration = Duration.zero,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
  });

  final int scale = 3;

  /// 判断是否是本地文件路径
  bool get isLocalFile {
    return cachedImageUrl.startsWith('/') || cachedImageUrl.startsWith('file://');
  }

  @override
  Widget build(BuildContext context) {
    if (isLocalFile) {
      return localImage();
    }
    return normalImage();
  }

  /// 本地文件图片
  Widget localImage() {
    final path = cachedImageUrl.startsWith('file://') 
        ? cachedImageUrl.replaceFirst('file://', '') 
        : cachedImageUrl;
    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }

  CachedNetworkImage normalImage() {
    return CachedNetworkImage(
      imageUrl: cachedImageUrl,
      cacheKey: cacheKey,
      placeholder: imageLoadingPlaceholder,
      fadeInDuration: imageFadeInDuration,
      fadeOutDuration: imageFadeOutDuration,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      memCacheWidth: width != null ? (width! * scale).toInt() : null,
      memCacheHeight: height != null ? (height! * scale).toInt() : null,
    );
  }
}
