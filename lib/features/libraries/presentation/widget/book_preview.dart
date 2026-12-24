import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/localization/localization_constants.dart';
import '../../../../core/shared.dart';

/// The book's first pages as a row of paper sheets. Tapping a page opens
/// [BookPreviewViewer] on it.
class BookPreviewStrip extends StatelessWidget {
  const BookPreviewStrip({required this.title, required this.pages, super.key});

  final String title;
  final List<String> pages;

  void _open(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) =>
            BookPreviewViewer(title: title, pages: pages, initialPage: index),
        transitionsBuilder: (_, Animation<double> a, _, Widget child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (pages.isEmpty) return const SizedBox.shrink();
    final bool dark = context.isDark;
    final Color accent = dark ? AppColors.primary300 : AppColors.primary600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary600,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              LocalizationConstants.libraryBookPreviewKey.tr(),
              style: TextStyle(
                fontFamily: 'Thmanyah Serif Display',
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: context.appTextPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'book_preview.pages'.tr(
                namedArgs: <String, String>{'count': '${pages.length}'},
              ),
              style: TextStyle(fontSize: 13, color: context.appTextTertiary),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _open(context, 0),
              style: TextButton.styleFrom(
                foregroundColor: accent,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'book_preview.see_all'.tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  HugeIcon(
                    icon: context.isRTL
                        ? HugeIcons.strokeRoundedArrowLeft01
                        : HugeIcons.strokeRoundedArrowRight01,
                    color: accent,
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 222,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: pages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) => AppEntrance(
              index: i,
              child: AppPressable(
                child: GestureDetector(
                  onTap: () => _open(context, i),
                  child: Column(
                    children: <Widget>[
                      Hero(
                        tag: 'preview-page-${pages[i]}',
                        child: _Sheet(url: pages[i], width: 132),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.appTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One page as a sheet of paper with a soft shadow.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.url, required this.width, this.radius = 10});

  final String url;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final double height = width * 1.414;
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: AppImage(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorWidget: const ColoredBox(color: Colors.white),
      ),
    );
  }
}

/// Full-screen reader for the preview: swipe between pages, pinch or
/// double tap to zoom, thumbnails to jump, drag down to close.
class BookPreviewViewer extends StatefulWidget {
  const BookPreviewViewer({
    required this.title,
    required this.pages,
    this.initialPage = 0,
    super.key,
  });

  final String title;
  final List<String> pages;
  final int initialPage;

  @override
  State<BookPreviewViewer> createState() => _BookPreviewViewerState();
}

class _BookPreviewViewerState extends State<BookPreviewViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage,
    viewportFraction: 0.9,
  );
  late final ScrollController _thumbs = ScrollController();
  late int _index = widget.initialPage;
  bool _zoomed = false;
  bool _chrome = true;
  double _drag = 0;

  @override
  void dispose() {
    _pages.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _go(int i) {
    HapticFeedback.selectionClick();
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPage(int i) {
    setState(() => _index = i);
    if (_thumbs.hasClients) {
      _thumbs.animateTo(
        (i * 58.0 - 120).clamp(0, _thumbs.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// While zoomed, or with two fingers down, only the zoom gesture may act.
  bool get _locked => _zoomed || _pinching;
  int _fingers = 0;
  bool _pinching = false;

  void _countFingers(int change) {
    _fingers = (_fingers + change).clamp(0, 10);
    // Stays locked until every finger is up, so lifting one doesn't turn pages.
    final bool pinching = _fingers >= 2 || (_pinching && _fingers > 0);
    if (pinching != _pinching) setState(() => _pinching = pinching);
  }

  @override
  Widget build(BuildContext context) {
    final double fade = (1 - _drag.abs() / 400).clamp(0.0, 1.0);
    final int total = widget.pages.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Color.lerp(
          Colors.transparent,
          const Color(0xFF0E1011),
          fade,
        ),
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Listener(
                onPointerDown: (_) => _countFingers(1),
                onPointerUp: (_) => _countFingers(-1),
                onPointerCancel: (_) => _countFingers(-1),
                child: GestureDetector(
                  onVerticalDragUpdate: _locked
                      ? null
                      : (DragUpdateDetails d) =>
                            setState(() => _drag += d.delta.dy),
                  onVerticalDragEnd: _locked
                      ? null
                      : (DragEndDetails d) {
                          if (_drag.abs() > 120 ||
                              d.velocity.pixelsPerSecond.dy.abs() > 900) {
                            Navigator.of(context).pop();
                          } else {
                            setState(() => _drag = 0);
                          }
                        },
                  onTap: () => setState(() => _chrome = !_chrome),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: _drag == 0 ? 220 : 0),
                    transform: Matrix4.translationValues(0, _drag, 0),
                    child: Directionality(
                      // Swiping left always goes to the next page, in Arabic too.
                      textDirection: ui.TextDirection.ltr,
                      child: PageView.builder(
                        controller: _pages,
                        physics: _locked
                            ? const NeverScrollableScrollPhysics()
                            : const BouncingScrollPhysics(),
                        onPageChanged: _onPage,
                        itemCount: total,
                        itemBuilder: (BuildContext context, int i) {
                          return AnimatedBuilder(
                            animation: _pages,
                            builder: (BuildContext context, Widget? child) {
                              double delta = 0;
                              if (_pages.hasClients &&
                                  _pages.position.haveDimensions) {
                                delta = (_pages.page! - i).abs().clamp(
                                  0.0,
                                  1.0,
                                );
                              }
                              return Transform.scale(
                                scale: 1 - delta * 0.08,
                                child: Opacity(
                                  opacity: 1 - delta * 0.4,
                                  child: child,
                                ),
                              );
                            },
                            child: _ZoomablePage(
                              url: widget.pages[i],
                              onZoomChanged: (bool z) {
                                if (z != _zoomed) setState(() => _zoomed = z);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // top bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              top: _chrome ? 0 : -120,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: <Widget>[
                      _GlassButton(
                        icon: HugeIcons.strokeRoundedCancel01,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Thmanyah Serif Display',
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'book_preview.page_of'.tr(
                            namedArgs: <String, String>{
                              'n': '${_index + 1}',
                              'total': '$total',
                            },
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // thumbnails
            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              bottom: _chrome ? 0 : -160,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'book_preview.zoom_hint'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 76,
                      child: Directionality(
                        // Same order as the pages above.
                        textDirection: ui.TextDirection.ltr,
                        child: ListView.separated(
                          controller: _thumbs,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: total,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (BuildContext context, int i) {
                            final bool on = i == _index;
                            return GestureDetector(
                              onTap: () => _go(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 50,
                                margin: EdgeInsets.symmetric(
                                  vertical: on ? 0 : 6,
                                ),
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: on
                                        ? AppColors.primary400
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: Opacity(
                                  opacity: on ? 1 : 0.6,
                                  child: AppImage(
                                    widget.pages[i],
                                    width: 50,
                                    height: 76,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter,
                                    errorWidget: const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomablePage extends StatefulWidget {
  const _ZoomablePage({required this.url, required this.onZoomChanged});

  final String url;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage>
    with SingleTickerProviderStateMixin {
  final TransformationController _t = TransformationController();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  Animation<Matrix4>? _tween;
  TapDownDetails? _tap;
  bool _isZoomed = false;

  void _setZoomed(bool z) {
    if (z == _isZoomed) return;
    setState(() => _isZoomed = z);
    widget.onZoomChanged(z);
  }

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      if (_tween != null) _t.value = _tween!.value;
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _t.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final bool zoomed = _t.value.getMaxScaleOnAxis() > 1.05;
    final Matrix4 end;
    if (zoomed) {
      end = Matrix4.identity();
    } else {
      final Offset p = _tap?.localPosition ?? Offset.zero;
      end = Matrix4.identity()
        ..translateByDouble(-p.dx * 1.5, -p.dy * 1.5, 0, 1)
        ..scaleByDouble(2.5, 2.5, 1, 1);
    }
    _tween = Matrix4Tween(
      begin: _t.value,
      end: end,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward(from: 0);
    _setZoomed(!zoomed);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (TapDownDetails d) => _tap = d,
      onDoubleTap: _toggleZoom,
      // The zoom gesture also listens to one finger and could take a page swipe
      // before the pager did. At normal size it gets a slop no swipe reaches;
      // pinching is measured separately and still works.
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          gestureSettings: _isZoomed
              ? MediaQuery.gestureSettingsOf(context)
              : const DeviceGestureSettings(touchSlop: 5000),
        ),
        child: InteractiveViewer(
          transformationController: _t,
          minScale: 1,
          maxScale: 4,
          // Pan only while zoomed, so a swipe at normal size turns the page.
          panEnabled: _isZoomed,
          onInteractionEnd: (_) =>
              _setZoomed(_t.value.getMaxScaleOnAxis() > 1.05),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 90),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final double w = (c.maxHeight / 1.414).clamp(0, c.maxWidth);
                  return Hero(
                    tag: 'preview-page-${widget.url}',
                    child: _Sheet(url: widget.url, width: w, radius: 6),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});

  final List<List<dynamic>> icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: HugeIcon(icon: icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
