import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

/// 通用视频播放组件
///
/// 特性：
/// - 上左右铺满
/// - 高度自适应，视频不变形
/// - 自动播放
/// - 循环播放
class VideoPlayerWidget extends StatefulWidget {
  /// 视频链接
  final String videoUrl;

  /// 是否自动播放，默认true
  final bool autoPlay;

  /// 是否循环播放，默认true
  final bool looping;

  /// 是否静音，默认false
  final bool muted;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.autoPlay = true,
    this.looping = true,
    this.muted = false,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isReady = false; // 视频是否准备好（有第一帧）

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  /// 初始化视频播放器
  void _initializeVideo() {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      // 添加监听器，监听视频状态变化
      _controller!.addListener(_videoListener);

      _controller!
          .initialize()
          .then((_) {
            if (mounted) {
              setState(() {
                _isInitialized = true;
              });

              if (widget.muted) {
                _controller!.setVolume(0);
              }

              if (widget.looping) {
                _controller!.setLooping(true);
              }

              // 等待第一帧加载完成
              if (widget.autoPlay) {
                _controller!.play().then((_) {
                  // 播放开始后，等待一小段时间确保第一帧已渲染
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted &&
                        _controller != null &&
                        _controller!.value.isInitialized) {
                      setState(() {
                        _isReady = true;
                      });
                    }
                  });
                });
              } else {
                // 不自动播放时，直接标记为准备好
                if (mounted) {
                  setState(() {
                    _isReady = true;
                  });
                }
              }
            }
          })
          .catchError((error) {
            if (mounted) {
              setState(() {
                _hasError = true;
              });
            }
            print('视频初始化失败: $error');
          });
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
      print('视频播放器创建失败: $e');
    }
  }

  /// 视频状态监听器
  void _videoListener() {
    if (_controller == null) return;

    // 当视频有第一帧时，标记为准备好
    if (_controller!.value.isInitialized &&
        _controller!.value.position > Duration.zero &&
        !_isReady &&
        mounted) {
      setState(() {
        _isReady = true;
      });
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      // 加载失败时显示占位图
      return SizedBox();

    }

    if (!_isInitialized || _controller == null || !_isReady) {
      return SizedBox();
  
    }

    // 计算视频宽高比
    final videoAspectRatio = _controller!.value.aspectRatio;
    final screenWidth = MediaQuery.of(context).size.width;

    // 根据视频宽高比和屏幕宽度计算高度
    double videoHeight = screenWidth / videoAspectRatio;

    return Container(
      width: double.infinity,
      height: videoHeight,
      color: Colors.transparent,
      child: Center(
        child: AspectRatio(
          aspectRatio: videoAspectRatio,
          child: VideoPlayer(_controller!),
        ),
      ),
    );
  }
}
