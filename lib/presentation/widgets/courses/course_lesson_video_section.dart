import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/course.dart';
import 'course_lesson_fullscreen_player.dart';
import 'course_lesson_video_controls_overlay.dart';

class CourseLessonVideoSection extends StatefulWidget {
  final CourseLesson lesson;
  final VoidCallback onVideoStarted;

  const CourseLessonVideoSection({super.key, required this.lesson, required this.onVideoStarted});

  @override
  State<CourseLessonVideoSection> createState() => _CourseLessonVideoSectionState();
}

class _CourseLessonVideoSectionState extends State<CourseLessonVideoSection> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _recordedView = false;
  bool _hasStarted = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  int _surfaceKey = 0;

  @override
  void initState() {
    super.initState();
    if (widget.lesson.isUploadedVideo && widget.lesson.videoFileUrl != null) {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.lesson.videoFileUrl!))
        ..initialize().then((_) {
          if (mounted) setState(() => _initialized = true);
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_controller == null) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _hasStarted = true;
        _controller!.play();
        if (!_recordedView) {
          _recordedView = true;
          widget.onVideoStarted();
        }
      }
    });
  }

  Future<void> _openFullscreen() async {
    if (_controller == null) return;
    setState(() => _isFullscreen = true);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CourseLessonFullscreenPlayer(controller: _controller!, onTogglePlay: _togglePlay)),
    );
    if (!mounted) return;
    setState(() {
      _isFullscreen = false;
      _showControls = true;
      _surfaceKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final thumb = widget.lesson.thumbnailUrl;
    if (_controller != null) {
      final ratio = _initialized && _controller!.value.aspectRatio > 0 ? _controller!.value.aspectRatio : 16 / 9;
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          color: Colors.black,
          child: AspectRatio(
            aspectRatio: ratio,
            child: GestureDetector(
              onTap: () => setState(() => _showControls = !_showControls),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_initialized && !_isFullscreen) VideoPlayer(_controller!, key: ValueKey(_surfaceKey)),
                  if (!_hasStarted && thumb != null && thumb.isNotEmpty) CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover),
                  if (!_initialized)
                    const Center(child: CircularProgressIndicator())
                  else if (!_isFullscreen && (_showControls || !_controller!.value.isPlaying))
                    CourseLessonVideoControlsOverlay(controller: _controller!, isFullscreen: false, onTogglePlay: _togglePlay, onToggleFullscreen: _openFullscreen),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: cs.primary),
        onPressed: () {
          if (!_recordedView) {
            _recordedView = true;
            widget.onVideoStarted();
          }
          openExternalUrl(widget.lesson.effectiveVideoUrl);
        },
        icon: const Icon(Icons.play_circle_outline),
        label: Text(context.tr('Ver Video de la Lección')),
      ),
    );
  }
}
