import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';
import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';
import 'package:reel_assignment/features/reels/presentation/bloc/reel_bloc.dart';
import 'package:reel_assignment/features/reels/presentation/widgets/reel_overlay_widget.dart';
import 'package:reel_assignment/features/reels/presentation/widgets/reel_player_widget.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final Map<int, VideoPlayerController> _controllers = {};
  final Set<int> _initializingIndexes = {};
  final Set<int> _likedIndexes = {};
  int _currentIndex = 0;
  List<ReelEntity> _reels = [];
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    context.read<ReelBloc>().add(const LoadReels());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _controllers[_currentIndex]?.pause();
    } else if (state == AppLifecycleState.resumed && !_isPaused) {
      _controllers[_currentIndex]?.play();
    }
  }

  void _onPageChanged(int index) {
    _controllers[_currentIndex]?.pause();
    setState(() {
      _currentIndex = index;
      _isPaused = false;
    });
    _controllers[_currentIndex]?.play();
    _preloadControllers(index);
    _disposeDistantControllers(index);
  }

  Future<void> _preloadControllers(int centerIndex) async {
    final start = (centerIndex - 1).clamp(0, _reels.length - 1);
    final end = (centerIndex + 3).clamp(0, _reels.length - 1);
    for (var i = start; i <= end; i++) {
      unawaited(_initializeController(i));
    }
  }

  Future<void> _initializeController(int index) async {
    if (_controllers.containsKey(index) ||
        _initializingIndexes.contains(index)) {
      return;
    }
    if (index < 0 || index >= _reels.length) return;
    _initializingIndexes.add(index);

    try {
      final fileInfo = await DefaultCacheManager().getFileFromCache(
        _reels[index].videoUrl,
      );
      VideoPlayerController controller;

      if (fileInfo != null) {
        controller = VideoPlayerController.file(fileInfo.file);
      } else {
        controller = VideoPlayerController.networkUrl(
          Uri.parse(_reels[index].videoUrl),
        );
        unawaited(DefaultCacheManager().getSingleFile(_reels[index].videoUrl));
      }

      await controller.initialize();
      controller.setLooping(true);

      if (!mounted) {
        controller.dispose();
        return;
      }

      _controllers[index] = controller;

      if (index == _currentIndex && !_isPaused) {
        controller.play();
      }

      setState(() {});
    } catch (_) {
      try {
        if (!mounted) return;
        final controller = VideoPlayerController.networkUrl(
          Uri.parse(_reels[index].videoUrl),
        );
        await controller.initialize();
        controller.setLooping(true);

        if (!mounted) {
          controller.dispose();
          return;
        }

        _controllers[index] = controller;
        if (index == _currentIndex && !_isPaused) {
          controller.play();
        }
        setState(() {});
      } catch (_) {}
    } finally {
      _initializingIndexes.remove(index);
    }
  }

  void _disposeDistantControllers(int centerIndex) {
    final keysToRemove = _controllers.keys
        .where((i) => (i - centerIndex).abs() > 4)
        .toList();
    for (final key in keysToRemove) {
      _controllers[key]?.dispose();
      _controllers.remove(key);
    }
  }

  void _onTap() {
    final controller = _controllers[_currentIndex];
    if (controller == null || !controller.value.isInitialized) return;

    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
        _isPaused = true;
      } else {
        controller.play();
        _isPaused = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: BlocConsumer<ReelBloc, ReelState>(
        listener: (context, state) {
          if (state is ReelLoaded) {
            _reels = state.reels;
            _preloadControllers(0);
          }
        },
        builder: (context, state) {
          return switch (state) {
            ReelInitial() || ReelLoading() => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            ReelError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.white54,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      message,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<ReelBloc>().add(const LoadReels()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            ReelLoaded(:final reels) =>
              reels.isEmpty
                  ? const Center(
                      child: Text(
                        'No reels found',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : PageView.builder(
                      controller: _pageController,
                      scrollDirection: Axis.vertical,
                      onPageChanged: _onPageChanged,
                      itemCount: reels.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: _onTap,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ReelPlayerWidget(controller: _controllers[index]),
                              ReelOverlayWidget(
                                reel: reels[index],
                                isLiked: _likedIndexes.contains(index),
                                onLikeTap: () {
                                  setState(() {
                                    if (_likedIndexes.contains(index)) {
                                      _likedIndexes.remove(index);
                                    } else {
                                      _likedIndexes.add(index);
                                    }
                                  });
                                },
                              ),
                              if (_controllers[index] != null &&
                                  _controllers[index]!.value.isInitialized)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: VideoProgressIndicator(
                                    _controllers[index]!,
                                    allowScrubbing: false,
                                    padding: EdgeInsets.zero,
                                    colors: const VideoProgressColors(
                                      playedColor: Colors.white,
                                      bufferedColor: Colors.white24,
                                      backgroundColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                              if (_isPaused && index == _currentIndex)
                                Center(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: const Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 48,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
          };
        },
      ),
    );
  }
}
