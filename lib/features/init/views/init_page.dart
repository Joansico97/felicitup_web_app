import 'dart:async';

import 'package:felicitup_web_app/core/extensions/extensions.dart';
import 'package:felicitup_web_app/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:felicitup_web_app/features/init/bloc/init_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../../core/utils/utils.dart';

class InitPage extends StatefulWidget {
  const InitPage({super.key});

  @override
  State<InitPage> createState() => _InitPageState();
}

class _InitPageState extends State<InitPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late VideoPlayerController? _controller;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isInitialized = false;
  bool _showControls = true;
  Timer? _hideControlsTimer;
  String? _videoError;
  bool _isDisposed = false;

  @override
  void initState() {
    String? felicitupId = Uri.base.queryParameters['id'];
    if (felicitupId == null) {
      final fragment = Uri.base.fragment;
      if (fragment.contains('?')) {
        final queryString = fragment.split('?')[1];
        final queryParameters = Uri.splitQueryString(queryString);
        felicitupId = queryParameters['id'];
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InitBloc>().add(
        InitEvent.getFelicitupData(
          felicitupId: felicitupId ?? '19HyurYg58at91hT1LET',
        ),
      );
    });

    _startHideControlsTimer();
    super.initState();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  Future<void> _initializeVideoPlayerFromUrl(String videoUrl) async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    _controller!.addListener(() {
      if (mounted && !_isDisposed) {
        setState(() {
          _position = _controller!.value.position;
        });
      }
    });

    try {
      await _controller!.initialize();
    } catch (error) {
      logger.error("Error initializing video player: $error");
      if (!_isDisposed) {
        setState(() {
          _videoError =
              'Ocurrió un error al cargar el video. Por favor, intente más tarde.';
        });
      }
      return;
    }

    if (mounted && !_isDisposed) {
      setState(() {
        _isInitialized = true;
        _duration = _controller!.value.duration;
        _position = _controller!.value.position;
        _isPlaying = false;
      });
    }
  }

  void _togglePlay() {
    if (_controller != null) {
      setState(() {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
          _isPlaying = false;
        } else {
          _controller!.play();
          _isPlaying = true;
        }
        _showControls = true;
        _startHideControlsTimer();
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: context.fullWidth,
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 24),
              Container(
                width: () {
                  final width = MediaQuery.of(context).size.width;
                  if (width >= 1200) {
                    return width * 0.5;
                  } else if (width >= 900) {
                    return width * 0.65;
                  } else if (width >= 600) {
                    return width * 0.9;
                  } else {
                    return width * 0.98;
                  }
                }(),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: context.colors.white,
                  borderRadius: BorderRadius.circular(context.sp(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.valueOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.asset(
                      Assets.images.logo.path,
                      fit: BoxFit.contain,
                      height: 77,
                    ),
                    SizedBox(height: context.sp(32)),
                    Image.asset(
                      Assets.images.logoLetter.path,
                      fit: BoxFit.contain,
                      width: 276,
                    ),
                    SizedBox(height: 12),
                    Container(
                      height: context.sp(1),
                      width: context.fullWidth,
                      color: context.colors.grey,
                    ),
                    SizedBox(height: 24),
                    Container(
                      width: context.fullWidth,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.sp(20)),
                        border: Border.all(color: context.colors.grey),
                      ),
                      child: BlocListener<InitBloc, InitState>(
                        listenWhen: (previous, current) =>
                            previous.currentFelicitup !=
                                current.currentFelicitup &&
                            current.currentFelicitup != null,
                        listener: (context, state) {
                          if (state.currentFelicitup?.finalVideoUrl != null &&
                              !_isInitialized) {
                            _initializeVideoPlayerFromUrl(
                              state.currentFelicitup!.finalVideoUrl!,
                            );
                          }
                        },
                        child: BlocBuilder<InitBloc, InitState>(
                          builder: (_, state) {
                            final felicitup = state.currentFelicitup;

                            if (felicitup == null) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                felicitup.owner.length > 2
                                    ? SizedBox(
                                        width: context.fullWidth,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${felicitup.reason} de',
                                              style: context.styles.header1,
                                            ),
                                            Wrap(
                                              children: [
                                                ...List.generate(
                                                  felicitup.owner.length,
                                                  (index) =>
                                                      index !=
                                                          felicitup
                                                                  .owner
                                                                  .length -
                                                              1
                                                      ? Text(
                                                          '${felicitup.owner[index].name} ',
                                                          style: context
                                                              .styles
                                                              .header1,
                                                        )
                                                      : Text(
                                                          'y ${felicitup.owner[index].name} ',
                                                          style: context
                                                              .styles
                                                              .header1,
                                                        ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      )
                                    : SizedBox(
                                        width: context.fullWidth,
                                        child: Text(
                                          '${felicitup.reason} de ${felicitup.owner[0].name}',
                                          style: context.styles.header1,
                                        ),
                                      ),
                                SizedBox(height: 12),
                                SizedBox(
                                  width: context.fullWidth,
                                  child: Text(
                                    felicitup.message ?? '',
                                    style: context.styles.subtitle,
                                  ),
                                ),
                                SizedBox(height: 12),
                                SizedBox(
                                  height: context.fullHeight * .5,
                                  width: 300,
                                  child: _videoError != null
                                      ? Center(
                                          child: Text(
                                            _videoError!,
                                            style: context.styles.header1
                                                .copyWith(color: Colors.red),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : _isInitialized
                                      ? _buildVideoPlayer()
                                      : const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                ),
                                SizedBox(height: 24),
                                SizedBox(
                                  width: context.fullWidth,
                                  child: Text(
                                    'Likes: ${felicitup.likes?.length}',
                                    style: context.styles.paragraph,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.screenPadding.bottom + 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Center(child: CircularProgressIndicator());
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });
        if (_showControls) {
          _startHideControlsTimer();
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: Container(color: context.colors.darkGrey)),
          AspectRatio(aspectRatio: 9 / 16, child: VideoPlayer(_controller!)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(_position),
                        style: context.styles.paragraph.copyWith(
                          shadows: const [
                            BoxShadow(color: Colors.black54, blurRadius: 2),
                          ],
                          color: context.colors.white,
                        ),
                      ),
                      Text(
                        _formatDuration(_duration),
                        style: context.styles.paragraph.copyWith(
                          shadows: const [
                            BoxShadow(color: Colors.black54, blurRadius: 2),
                          ],
                          color: context.colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(context.sp(10)),
                    child: VideoProgressIndicator(
                      _controller!,
                      allowScrubbing: true,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      colors: VideoProgressColors(
                        playedColor: context.colors.orange,
                        bufferedColor: context.colors.lightGrey,
                        backgroundColor: context.colors.darkGrey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: Duration(milliseconds: 200),
              child: IconButton(
                padding: EdgeInsets.zero,
                iconSize: 50,
                icon: Icon(
                  _isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: context.colors.white.valueOpacity(.8),
                ),
                onPressed: _togglePlay,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
