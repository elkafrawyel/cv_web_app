import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/site_strings.dart';
import '../models/project.dart';
import '../site_router.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// A row of the app's store screenshots. Each opens full screen.
class ScreenshotGallery extends StatefulWidget {
  final Project project;

  const ScreenshotGallery(this.project, {super.key});

  @override
  State<ScreenshotGallery> createState() => _ScreenshotGalleryState();
}

class _ScreenshotGalleryState extends State<ScreenshotGallery> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _page(int direction) {
    final position = _scroll.position;
    final target = (position.pixels + direction * position.viewportDimension * 0.8).clamp(0.0, position.maxScrollExtent);
    _scroll.animateTo(
      target,
      duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shots = widget.project.screenshots;
    final height = context.isSmall ? 380.0 : 480.0;
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Heading(strings.screenshots, size: 25)),
            if (!context.isSmall) ...[
              _arrow(Icons.chevron_left_rounded, strings.previousScreenshots, () => _page(-1)),
              const SizedBox(width: 8),
              _arrow(Icons.chevron_right_rounded, strings.nextScreenshots, () => _page(1)),
            ],
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: height,
          // Mouse users can drag the row too
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: ListView.separated(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              itemCount: shots.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) => _Thumbnail(
                url: shots[index],
                height: height,
                label: strings.screenshotOf(widget.project.name, index + 1, shots.length),
                border: colors.line,
                onTap: () => _ScreenshotViewer.show(context, widget.project, index),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback onPressed) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    style: IconButton.styleFrom(
      fixedSize: const Size(44, 44),
      side: BorderSide(color: context.colors.line, width: 1.5),
    ),
    icon: Icon(icon, color: context.colors.ink),
  );
}

class _Thumbnail extends StatelessWidget {
  final String url;
  final double height;
  final String label;
  final Color border;
  final VoidCallback onTap;

  const _Thumbnail({required this.url, required this.height, required this.label, required this.border, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: HoverBuilder(
      builder: (context, hovered) => AnimatedScale(
        scale: hovered ? 1.02 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Hero(
                tag: url,
                child: StoreImage(url, height: height - 2),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// An image from a store page, with a placeholder while it loads. Hidden if it fails.
class StoreImage extends StatelessWidget {
  final String url;
  final double? height;
  final BoxFit? fit;

  const StoreImage(this.url, {super.key, this.height, this.fit});

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    height: height,
    fit: fit,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, loadedAtOnce) => frame == null && !loadedAtOnce && height != null
        // A phone-shaped space, so the row doesn't jump when the image arrives
        ? Container(width: height! * 9 / 16, height: height, color: context.colors.line.withValues(alpha: 0.5))
        : child,
    errorBuilder: (context, error, stack) => const SizedBox.shrink(),
  );
}

/// Full-screen screenshots, one at a time.
class _ScreenshotViewer extends StatefulWidget {
  final Project project;
  final int initial;

  const _ScreenshotViewer(this.project, this.initial);

  static void show(BuildContext context, Project project, int index) => SiteRouter.of(context).showPopup(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: context.strings.close,
      barrierColor: const Color(0xF2050810),
      transitionDuration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
      reverseTransitionDuration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
      pageBuilder: (context, animation, _) => FadeTransition(
        opacity: animation,
        // Gives the text its theme; without it Flutter underlines it in yellow
        child: Material(type: MaterialType.transparency, child: _ScreenshotViewer(project, index)),
      ),
    ),
  );

  @override
  State<_ScreenshotViewer> createState() => _ScreenshotViewerState();
}

class _ScreenshotViewerState extends State<_ScreenshotViewer> {
  late final PageController _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  List<String> get _shots => widget.project.screenshots;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index < 0 || index >= _shots.length) return;
    _pages.animateToPage(
      index,
      duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = context.isSmall;
    final strings = context.strings;
    // The arrow keys go the way the pictures are laid out, which is from the right in Arabic
    final step = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    Widget button(IconData icon, String tooltip, VoidCallback? onPressed) => IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size(52, 52),
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.04),
      ),
      icon: Icon(icon, color: Colors.white.withValues(alpha: onPressed == null ? 0.3 : 1), size: 28),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(_index - step),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(_index + step),
      },
      child: Focus(
        autofocus: true,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: strings.screenshotsOf(widget.project.name),
          child: SafeArea(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: _shots.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => Padding(
                    padding: EdgeInsets.fromLTRB(isSmall ? 12 : 96, 72, isSmall ? 12 : 96, 24),
                    child: Center(
                      child: Semantics(
                        image: true,
                        label: strings.screenshotOf(widget.project.name, index + 1, _shots.length),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(isSmall ? 16 : 24),
                          child: Hero(
                            tag: _shots[index],
                            child: StoreImage(_shots[index], fit: BoxFit.contain),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 12,
                  start: 20,
                  end: 12,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${widget.project.name}  ·  ${_index + 1} / ${_shots.length}',
                          style: sans(16, Colors.white, weight: FontWeight.w600),
                        ),
                      ),
                      button(Icons.close_rounded, strings.close, () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
                if (!isSmall) ...[
                  PositionedDirectional(
                    start: 20,
                    top: 0,
                    bottom: 0,
                    child: Center(child: button(Icons.chevron_left_rounded, strings.previous, _index == 0 ? null : () => _go(_index - 1))),
                  ),
                  PositionedDirectional(
                    end: 20,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: button(
                        Icons.chevron_right_rounded,
                        strings.next,
                        _index == math.max(0, _shots.length - 1) ? null : () => _go(_index + 1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
