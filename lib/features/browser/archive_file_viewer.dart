import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/media_viewer_constants.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_body_view.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_find_bar.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';


class ArchiveFileViewer extends StatelessWidget {
  final Uint8List bytes;
  final String fileName;

  /// Show any file without NUL bytes that decodes as UTF-8 as text, whatever
  /// it is called.
  final bool sniffText;

  /// Buttons for the app bar.
  final List<Widget> actions;

  const ArchiveFileViewer({
    super.key,
    required this.bytes,
    required this.fileName,
    this.sniffText = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    final isImage = MediaViewerConstants.isImage(fileName);
    // RTF is drawn by the same widget a vault file gets; it takes bytes, so an
    // archive entry needs no staging file.
    if (ext == 'rtf') return _ArchiveRtfScreen(bytes: bytes, fileName: fileName);
    final knownText = const {'txt', 'md', 'csv', 'json', 'xml'}.contains(ext);
    final isText =
        knownText || (sniffText && !isImage && !bytes.contains(0));

    // On a desktop window the back arrow and file name go into the window's
    // title bar instead of a second bar under it.
    return CaptionScaffold(
      // Pictures sit on black, like in the media viewer.
      backgroundColor: isImage ? Colors.black : null,
      appBar: AppBar(
        title: Text(fileName),
        elevation: 0,
        backgroundColor: isImage ? Colors.black : null,
        foregroundColor: isImage ? Colors.white : null,
        actions: actions,
      ),
      // The picture fills the body so its zoom can use the whole screen; the
      // other previews are small and stay centred.
      body: isImage
          ? _ZoomableArchiveImage(bytes: bytes)
          : Center(child: _buildContent(context, isText, knownText)),
    );
  }

  Widget _buildContent(BuildContext context, bool isText, bool knownText) {
    if (isText) {
      String? text;
      Object? error;
      try {
        text = utf8.decode(bytes);
      } catch (e) {
        error = e;
      }

      if (error != null && knownText) {
        return Text(context.l10n.archiveErrorReadingFile('$error'));
      }
      if (error == null) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: SelectableText(
              text ?? '',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        );
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.insert_drive_file_outlined, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text(
          context.l10n.archivePreviewNotAvailableMessage,
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    );
  }
}

/// An `.rtf` entry: the document, with a find button in the bar (it is a
/// screen of its own because the find bar has state to keep).
class _ArchiveRtfScreen extends StatefulWidget {
  const _ArchiveRtfScreen({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  @override
  State<_ArchiveRtfScreen> createState() => _ArchiveRtfScreenState();
}

class _ArchiveRtfScreenState extends State<_ArchiveRtfScreen> {
  final RtfFindController _find = RtfFindController();

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CaptionScaffold(
      appBar: AppBar(
        title: Text(widget.fileName),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: context.l10n.textEditorFindTooltip,
            onPressed: _find.open,
          ),
        ],
      ),
      body: RtfBytesView(bytes: widget.bytes, fileName: widget.fileName, findController: _find),
    );
  }
}

/// A picture that pinch- and double-tap-zooms across the whole screen, the way
/// the media viewer's pictures do.
///
/// A bare [InteractiveViewer] around an [Image] inside a [Center] sizes itself
/// to the picture and clips the zoom to that rectangle, so the picture grows
/// inside a fixed box instead of getting bigger on screen. Here the viewer is
/// the size of the screen and the picture is contained inside it.
class _ZoomableArchiveImage extends StatefulWidget {
  const _ZoomableArchiveImage({required this.bytes});

  final Uint8List bytes;

  @override
  State<_ZoomableArchiveImage> createState() => _ZoomableArchiveImageState();
}

class _ZoomableArchiveImageState extends State<_ZoomableArchiveImage>
    with SingleTickerProviderStateMixin {
  /// Same target scale the media viewer's double-tap zooms to.
  static const double _doubleTapScale = 3.5;

  final TransformationController _controller = TransformationController();
  late final AnimationController _animationController;
  Animation<Matrix4>? _animation;
  Offset? _doubleTapPosition;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: MediaViewerConstants.animationDuration,
    )..addListener(() {
        final animation = _animation;
        if (animation != null) _controller.value = animation.value;
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(Matrix4 target) {
    _animation = Matrix4Tween(begin: _controller.value, end: target).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _animationController.forward(from: 0.0);
  }

  void _onDoubleTap(Size viewport) {
    // Zoomed in: a double tap puts the picture back, wherever you tap.
    if (_controller.value.getMaxScaleOnAxis() > 1.01) {
      _animateTo(Matrix4.identity());
      return;
    }
    const scale = _doubleTapScale;
    final position = _doubleTapPosition ?? viewport.center(Offset.zero);
    // Keep the point that was tapped under the finger, without scrolling past
    // the picture's edges.
    final tx = (-position.dx * (scale - 1)).clamp(
      viewport.width * (1 - scale),
      0.0,
    );
    final ty = (-position.dy * (scale - 1)).clamp(
      viewport.height * (1 - scale),
      0.0,
    );
    _animateTo(
      Matrix4.identity()
        ..translateByDouble(tx, ty, 0.0, 1.0)
        ..scaleByDouble(scale, scale, 1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onDoubleTapDown: (details) =>
              _doubleTapPosition = details.localPosition,
          onDoubleTap: () => _onDoubleTap(viewport),
          child: InteractiveViewer(
            transformationController: _controller,
            minScale: 1.0,
            maxScale: MediaViewerConstants.maxImageZoom,
            onInteractionStart: (_) => _animationController.stop(),
            child: SizedBox.expand(
              child: Image.memory(
                widget.bytes,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Text(
                    context.l10n.invalidOrCorruptedImageMessage,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
