import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/course.dart';

class CourseLessonVideoSection extends StatefulWidget {
  final CourseLesson lesson;
  final VoidCallback onVideoStarted;

  const CourseLessonVideoSection({
    super.key,
    required this.lesson,
    required this.onVideoStarted,
  });

  @override
  State<CourseLessonVideoSection> createState() =>
      _CourseLessonVideoSectionState();
}

class _CourseLessonVideoSectionState extends State<CourseLessonVideoSection> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _recordedView = false;

  @override
  void initState() {
    super.initState();
    if (widget.lesson.isUploadedVideo && widget.lesson.videoFileUrl != null) {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.lesson.videoFileUrl!),
      )..initialize().then((_) {
          if (mounted) setState(() => _initialized = true);
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _triggerViewRecord() {
    if (_recordedView) return;
    _recordedView = true;
    widget.onVideoStarted();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_controller != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          color: Colors.black,
          child: _initialized
              ? AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller!),
                      IconButton.filled(
                        onPressed: () {
                          setState(() {
                            if (_controller!.value.isPlaying) {
                              _controller!.pause();
                            } else {
                              _controller!.play();
                              _triggerViewRecord();
                            }
                          });
                        },
                        icon: Icon(_controller!.value.isPlaying ? Icons.pause : Icons.play_arrow),
                      ),
                    ],
                  ),
                )
              : const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: cs.primary),
        onPressed: () {
          _triggerViewRecord();
          openExternalUrl(widget.lesson.effectiveVideoUrl);
        },
        icon: const Icon(Icons.play_circle_outline),
        label: Text(context.tr('Ver Video de la Lección')),
      ),
    );
  }
}
