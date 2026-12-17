import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/shared.dart';
import '../../data/data_sources/library_tabs_remote_data_source.dart';
import '../widget/library_tab_views.dart';

/// Listen to an audiobook while reading along: the chapter is laid out as a
/// book page, the word being spoken is highlighted in place, and the page
/// scrolls with the narrator. Tap any word to jump the audio there.
class AudiobookPlayerScreen extends StatefulWidget {
  const AudiobookPlayerScreen({super.key, required this.book});

  final Audiobook book;

  static Future<void> open(BuildContext context, Audiobook book) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AudiobookPlayerScreen(book: book),
      ),
    );
  }

  @override
  State<AudiobookPlayerScreen> createState() => _AudiobookPlayerScreenState();
}

class _AudiobookPlayerScreenState extends State<AudiobookPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  final ScrollController _scroll = ScrollController();

  /// The word being spoken, or -1 before the first one.
  final ValueNotifier<int> _word = ValueNotifier<int>(-1);
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;

  int _index = 0;
  bool _failed = false;

  /// Whether the page follows the narrator; off once the reader scrolls.
  bool _follow = true;

  /// Word timings per chapter; null while loading.
  final Map<int, ChapterTranscript?> _transcripts = <int, ChapterTranscript?>{};
  final Set<int> _noTranscript = <int>{};

  List<GlobalKey> _paragraphKeys = <GlobalKey>[];
  int _shownParagraph = -1;

  List<AudioChapter> get _chapters => widget.book.chapters;
  ChapterTranscript? get _transcript => _transcripts[_index];

  @override
  void initState() {
    super.initState();
    _stateSub = _player.playerStateStream.listen((PlayerState s) {
      if (s.processingState == ProcessingState.completed &&
          _index < _chapters.length - 1) {
        _play(_index + 1);
      }
    });
    _posSub = _player
        .createPositionStream(
          minPeriod: const Duration(milliseconds: 50),
          maxPeriod: const Duration(milliseconds: 100),
        )
        .listen(_onPosition);
    if (_chapters.isNotEmpty) _play(0);
  }

  void _onPosition(Duration position) {
    final ChapterTranscript? t = _transcript;
    if (t == null) return;
    final int word = t.wordAt(position.inMilliseconds / 1000);
    if (word == _word.value) return;
    _word.value = word;
    final int paragraph = t.paragraphOf(word);
    if (_follow && paragraph != _shownParagraph) _reveal(paragraph);
  }

  /// Scrolls the page so [paragraph] sits in the upper third of the screen.
  void _reveal(int paragraph, {bool animate = true}) {
    _shownParagraph = paragraph;
    if (paragraph == 0) {
      // Keep the chapter title in view while the first paragraph is read.
      if (_scroll.hasClients && _scroll.offset > 0) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      }
      return;
    }
    if (paragraph >= _paragraphKeys.length) return;
    final BuildContext? target = _paragraphKeys[paragraph].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      alignment: 0.2,
      duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _play(int index) async {
    setState(() {
      _index = index;
      _failed = false;
      _follow = true;
      _shownParagraph = -1;
      _word.value = -1;
      _paragraphKeys = _keysFor(_transcripts[index]);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _loadTranscript(index);
    try {
      await _player.setUrl(_chapters[index].url);
      unawaited(_player.play());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  List<GlobalKey> _keysFor(ChapterTranscript? t) => t == null
      ? <GlobalKey>[]
      : List<GlobalKey>.generate(t.paragraphs.length, (_) => GlobalKey());

  Future<void> _loadTranscript(int index) async {
    final AudioChapter chapter = _chapters[index];
    if (!chapter.hasTranscript) {
      setState(() => _noTranscript.add(index));
      return;
    }
    if (_transcripts.containsKey(index)) return;
    _transcripts[index] = null;
    try {
      final ChapterTranscript t = await sl<LibraryTabsRemoteDataSource>()
          .getTranscript(widget.book.id, chapter.index);
      if (!mounted) return;
      setState(() {
        _transcripts[index] = t;
        if (index == _index) _paragraphKeys = _keysFor(t);
      });
    } catch (_) {
      _transcripts.remove(index);
      if (mounted) setState(() => _noTranscript.add(index));
    }
  }

  void _seekTo(double seconds) {
    _player.seek(Duration(milliseconds: (seconds * 1000).round()));
    setState(() => _follow = true);
    if (!_player.playing) _player.play();
  }

  void _followAgain() {
    setState(() => _follow = true);
    final ChapterTranscript? t = _transcript;
    if (t != null) _reveal(t.paragraphOf(_word.value));
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _posSub?.cancel();
    _player.dispose();
    _scroll.dispose();
    _word.dispose();
    super.dispose();
  }

  Color get _accent =>
      context.isDark ? AppColors.primary300 : AppColors.forestGreen;
  Color get _onAccent =>
      context.isDark ? AppColors.libraryGreen : Colors.white;

  @override
  Widget build(BuildContext context) {
    final Audiobook book = widget.book;
    final Color paper = context.isDark
        ? const Color(0xFF1B1F18)
        : const Color(0xFFFBF8F0);

    return Scaffold(
      backgroundColor: context.isDark
          ? const Color(0xFF121510)
          : const Color(0xFFF1EDE2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: context.appTextPrimary,
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radius4),
              child: AppImage(
                book.coverImageUrl,
                width: 32,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: AppSpacing.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: context.appTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${book.authorName} · '
                    '${libraryTabText('narrated_by', args: <String>[book.narrator])}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: context.appTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: libraryTabText(
              'chapters',
              args: <String>['${_chapters.length}'],
            ),
            onPressed: _showChapters,
            icon: const Icon(Icons.format_list_bulleted_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.fromLTRB(
                    AppSpacing.spacing12,
                    AppSpacing.spacing4,
                    AppSpacing.spacing12,
                    0,
                  ),
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.radius12),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: NotificationListener<UserScrollNotification>(
                    onNotification: (UserScrollNotification n) {
                      if (_follow && _transcript != null) {
                        setState(() => _follow = false);
                      }
                      return false;
                    },
                    child: _page(book),
                  ),
                ),
                if (!_follow && _transcript != null)
                  Positioned(
                    bottom: AppSpacing.spacing16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: _onAccent,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: _followAgain,
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: Text(libraryTabText('follow_along')),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _controls(),
        ],
      ),
    );
  }

  Widget _page(Audiobook book) {
    final ChapterTranscript? t = _transcript;
    final bool rtl = book.language.startsWith('ar');
    final TextStyle body = AppTextStyles.titleMedium.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      height: 1.75,
      color: context.appTextPrimary,
    );

    final Widget heading = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing24),
      child: Column(
        children: <Widget>[
          Text(
            _chapters.isEmpty ? '' : _chapters[_index].title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(
              color: context.appTextPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing8),
          Text(
            '— ${_index + 1} / ${_chapters.length} —',
            style: AppTextStyles.caption.copyWith(color: _accent),
          ),
        ],
      ),
    );

    Widget message(String text, {bool spinner = false}) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.spacing32),
      child: Column(
        children: <Widget>[
          if (spinner)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.spacing12),
              child: CircularProgressIndicator(color: _accent),
            ),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: context.appTextSecondary,
            ),
          ),
        ],
      ),
    );

    final List<Widget> children = <Widget>[heading];
    if (t != null) {
      for (int p = 0; p < t.paragraphs.length; p++) {
        children.add(
          Padding(
            key: p < _paragraphKeys.length ? _paragraphKeys[p] : null,
            padding: const EdgeInsets.only(bottom: AppSpacing.spacing16),
            child: _Paragraph(
              transcript: t,
              range: t.paragraphs[p],
              current: _word,
              style: body,
              accent: _accent,
              onAccent: _onAccent,
              onSeek: _seekTo,
            ),
          ),
        );
      }
      children.add(const SizedBox(height: 240));
    } else if (_noTranscript.contains(_index)) {
      children.add(message(libraryTabText('no_text')));
    } else {
      children.add(message(libraryTabText('loading_text'), spinner: true));
    }

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ],
      ),
    );
  }

  Widget _controls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing16,
        AppSpacing.spacing8,
        AppSpacing.spacing16,
        AppSpacing.spacing8,
      ),
      decoration: BoxDecoration(
        color: context.appCard,
        border: Border(
          top: BorderSide(
            color: context.isDark ? AppColors.outlineDark : AppColors.primary100,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (_failed)
              Text(
                libraryTabText('audio_failed'),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.error500,
                ),
              ),
            StreamBuilder<Duration?>(
              stream: _player.durationStream,
              builder: (BuildContext context, AsyncSnapshot<Duration?> d) {
                final Duration total = d.data ?? Duration.zero;
                return StreamBuilder<Duration>(
                  stream: _player.positionStream,
                  builder: (BuildContext context, AsyncSnapshot<Duration> p) {
                    final Duration pos = p.data ?? Duration.zero;
                    final double max = total.inMilliseconds.toDouble();
                    final double value = max <= 0
                        ? 0
                        : pos.inMilliseconds.clamp(0, max).toDouble();
                    final TextStyle time = AppTextStyles.caption.copyWith(
                      color: context.appTextSecondary,
                    );
                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: <Widget>[
                          Text(formatDuration(pos.inSeconds), style: time),
                          Expanded(
                            child: Slider(
                              value: value,
                              max: max <= 0 ? 1 : max,
                              activeColor: _accent,
                              inactiveColor: context.isDark
                                  ? AppColors.outlineDark
                                  : AppColors.primary100,
                              onChanged: max <= 0
                                  ? null
                                  : (double v) {
                                      _player.seek(
                                        Duration(milliseconds: v.round()),
                                      );
                                      _followAgain();
                                    },
                            ),
                          ),
                          Text(formatDuration(total.inSeconds), style: time),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  IconButton(
                    iconSize: 32,
                    color: _accent,
                    onPressed: _index > 0 ? () => _play(_index - 1) : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  IconButton(
                    iconSize: 30,
                    color: _accent,
                    onPressed: () => _player.seek(
                      _player.position - const Duration(seconds: 10),
                    ),
                    icon: const Icon(Icons.replay_10_rounded),
                  ),
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder:
                        (BuildContext context, AsyncSnapshot<PlayerState> s) {
                          final PlayerState? state = s.data;
                          final bool busy =
                              state?.processingState ==
                                  ProcessingState.loading ||
                              state?.processingState ==
                                  ProcessingState.buffering;
                          final bool playing = state?.playing ?? false;
                          return Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                            child: busy
                                ? Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: CircularProgressIndicator(
                                      color: _onAccent,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : IconButton(
                                    iconSize: 38,
                                    color: _onAccent,
                                    onPressed: playing
                                        ? _player.pause
                                        : _player.play,
                                    icon: Icon(
                                      playing
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                  ),
                          );
                        },
                  ),
                  IconButton(
                    iconSize: 30,
                    color: _accent,
                    onPressed: () => _player.seek(
                      _player.position + const Duration(seconds: 30),
                    ),
                    icon: const Icon(Icons.forward_30_rounded),
                  ),
                  IconButton(
                    iconSize: 32,
                    color: _accent,
                    onPressed: _index < _chapters.length - 1
                        ? () => _play(_index + 1)
                        : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChapters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.appCard,
      builder: (BuildContext sheet) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing16,
          0,
          AppSpacing.spacing16,
          AppSpacing.spacing24,
        ),
        children: <Widget>[
          Text(
            libraryTabText('chapters', args: <String>['${_chapters.length}']),
            style: AppTextStyles.titleMedium.copyWith(
              color: _accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (int i = 0; i < _chapters.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                i == _index
                    ? Icons.graphic_eq_rounded
                    : Icons.play_circle_outline,
                color: _accent,
              ),
              title: Text(
                _chapters[i].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: i == _index ? _accent : context.appTextPrimary,
                  fontWeight: i == _index ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              trailing: Text(
                formatDuration(_chapters[i].seconds),
                textDirection: TextDirection.ltr,
                style: AppTextStyles.caption.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
              onTap: () {
                Navigator.of(sheet).pop();
                _play(i);
              },
            ),
        ],
      ),
    );
  }
}

/// One paragraph of the page. It rebuilds only when the spoken word enters,
/// moves inside, or leaves it, so a long chapter stays smooth.
class _Paragraph extends StatefulWidget {
  const _Paragraph({
    required this.transcript,
    required this.range,
    required this.current,
    required this.style,
    required this.accent,
    required this.onAccent,
    required this.onSeek,
  });

  final ChapterTranscript transcript;
  final (int, int) range;
  final ValueNotifier<int> current;
  final TextStyle style;
  final Color accent;
  final Color onAccent;
  final ValueChanged<double> onSeek;

  @override
  State<_Paragraph> createState() => _ParagraphState();
}

class _ParagraphState extends State<_Paragraph> {
  late List<TapGestureRecognizer> _taps;

  /// The spoken word if it is in this paragraph; otherwise -1 (not reached)
  /// or the paragraph's end (already read).
  late int _state;

  @override
  void initState() {
    super.initState();
    final (int a, int b) = widget.range;
    _taps = List<TapGestureRecognizer>.generate(
      b - a,
      (int i) => TapGestureRecognizer()
        ..onTap = () => widget.onSeek(widget.transcript.words[a + i].start),
    );
    _state = _stateFor(widget.current.value);
    widget.current.addListener(_onWord);
  }

  int _stateFor(int word) {
    final (int a, int b) = widget.range;
    if (word < a) return -1;
    if (word >= b) return b;
    return word;
  }

  void _onWord() {
    final int next = _stateFor(widget.current.value);
    if (next != _state) setState(() => _state = next);
  }

  @override
  void dispose() {
    widget.current.removeListener(_onWord);
    for (final TapGestureRecognizer t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (int a, int b) = widget.range;
    final bool active = _state >= a && _state < b;
    final TextStyle read = widget.style.copyWith(color: widget.accent);
    final TextStyle unread = widget.style;
    final TextStyle now = widget.style.copyWith(
      color: widget.onAccent,
      background: Paint()
        ..color = widget.accent
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 6
        ..style = PaintingStyle.fill,
    );

    final List<InlineSpan> spans = <InlineSpan>[];
    for (int i = a; i < b; i++) {
      final TextStyle style = i == _state
          ? now
          : (i < _state || _state == b)
          ? read
          : unread;
      spans.add(
        TextSpan(
          text: widget.transcript.words[i].text,
          style: style,
          recognizer: _taps[i - a],
        ),
      );
      if (i < b - 1) spans.add(TextSpan(text: ' ', style: unread));
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: active || _state == -1 ? 1 : 0.75,
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.start,
      ),
    );
  }
}
