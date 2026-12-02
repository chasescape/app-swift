import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// 引导页顶部视频区域：上左右为 0，按视频宽高比放入
class EntryInitVideo extends StatefulWidget {
  final String videoAssetPath;

  const EntryInitVideo({
    super.key,
    required this.videoAssetPath,
  });

  @override
  State<EntryInitVideo> createState() => _EntryInitVideoState();
}

class _EntryInitVideoState extends State<EntryInitVideo> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(EntryInitVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoAssetPath != widget.videoAssetPath) {
      _controller?.dispose();
      _controller = null;
      _isInitialized = false;
      _hasError = false;
      _initializeVideo();
    }
  }

  void _initializeVideo() {
    _controller = VideoPlayerController.asset(widget.videoAssetPath);
    _controller!
        .initialize()
        .then((_) {
          if (mounted) {
            setState(() => _isInitialized = true);
            _controller!.setLooping(true);
            _controller!.setVolume(0);
            _controller!.play();
          }
        })
        .catchError((e) {
          if (mounted) setState(() => _hasError = true);
        });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const SizedBox.shrink();
    }
    if (!_isInitialized || _controller == null) {
      return Container(
        color: Colors.transparent,
        alignment: Alignment.topCenter,
        child: const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: _controller!.value.size.width,
          height: _controller!.value.size.height,
          child: VideoPlayer(_controller!),
        ),
      ),
    );
  }
}
