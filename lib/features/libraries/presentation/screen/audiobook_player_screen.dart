import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/shared.dart';
import '../../data/data_sources/audiobook_progress_store.dart';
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

  final AudiobookProgressStore _store = AudiobookProgressStore(
    sl<SharedPreferences>(),
  );
  double _speed = 1;
  DateTime _lastSave = DateTime.fromMillisecondsSinceEpoch(0);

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
      if (s.processingState == ProcessingState.completed) {
        if (_index < _chapters.length - 1) {
          _play(_index + 1);
        } else {
          _store.clear(widget.book.id); // finished: next time starts over
        }
      } else if (!s.playing) {
        _save();
      }
    });
    _posSub = _player
        .createPositionStream(
          minPeriod: const Duration(milliseconds: 50),
          maxPeriod: const Duration(milliseconds: 100),
        )
        .listen(_onPosition);
    _speed = _store.speed;
    _player.setSpeed(_speed);
    if (_chapters.isEmpty) return;

    final AudiobookProgress? saved = _store.load(widget.book.id);
    if (saved != null &&
        saved.chapter < _chapters.length &&
        (saved.chapter > 0 || saved.position.inSeconds >= 5)) {
      _play(saved.chapter, at: saved.position);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 5),
            content: Text(
              libraryTabText(
                'resumed',
                args: <String>[
                  '${saved.chapter + 1}',
                  formatDuration(saved.position.inSeconds),
                ],
              ),
            ),
            action: SnackBarAction(
              label: libraryTabText('start_over'),
              onPressed: () => _play(0),
            ),
          ),
        );
      });
    } else {
      _play(0);
    }
  }

  /// Remembers the chapter and position so the book reopens here.
  void _save() {
    if (_chapters.isEmpty) return;
    _lastSave = DateTime.now();
    _store.save(widget.book.id, _index, _player.position);
  }

  void _setSpeed(double value) {
    setState(() => _speed = value);
    _player.setSpeed(value);
    _store.saveSpeed(value);
  }

  void _stepSpeed(int direction) {
    final List<double> all = AudiobookProgressStore.speeds;
    final int i = all.indexOf(_speed) + direction;
    if (i >= 0 && i < all.length) _setSpeed(all[i]);
  }

  void _onPosition(Duration position) {
    if (_player.playing &&
        DateTime.now().difference(_lastSave) > const Duration(seconds: 5)) {
      _save();
    }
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

  Future<void> _play(int index, {Duration at = Duration.zero}) async {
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
      await _player.setUrl(_chapters[index].url, initialPosition: at);
      _save();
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
    _save();
    _stateSub?.cancel();
    _posSub?.cancel();
    _player.dispose();
    _scroll.dispose();
    _word.dispose();
    super.dispose();
  }

  /// Colours of the reading page and player bar, in the app's greens.
  bool get _dark => context.isDark;
  Color get _accent => _dark ? AppColors.primary300 : AppColors.forestGreen;
  Color get _bar => _dark ? const Color(0xFF0F2605) : AppColors.libraryGreen;

  @override
  Widget build(BuildContext context) {
    final Audiobook book = widget.book;

    return Scaffold(
      backgroundColor: _dark
          ? AppColors.neutralBackgroundDark
          : AppColors.neutralBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _dark ? AppColors.primary300 : AppColors.libraryGreen,
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.radius4),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.radius4),
                child: AppImage(
                  book.coverImageUrl,
                  width: 34,
                  height: 50,
                  fit: BoxFit.cover,
                ),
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
                      color: _dark
                          ? AppColors.textPrimaryDark
                          : AppColors.libraryGreen,
                      fontWeight: FontWeight.w700,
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
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.spacing8),
            child: IconButton.filledTonal(
              style: IconButton.styleFrom(
                backgroundColor: _dark
                    ? AppColors.surfaceDark
                    : AppColors.primary100,
                foregroundColor: _accent,
              ),
              tooltip: libraryTabText(
                'chapters',
                args: <String>['${_chapters.length}'],
              ),
              onPressed: _showChapters,
              icon: const Icon(Icons.format_list_bulleted_rounded),
            ),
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
                    AppSpacing.spacing16,
                    AppSpacing.spacing4,
                    AppSpacing.spacing16,
                    0,
                  ),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: _dark ? AppColors.cardDark : AppColors.card,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.radius20),
                    ),
                    border: Border.all(
                      color: _dark
                          ? AppColors.outlineDark
                          : AppColors.primary100,
                    ),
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
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  bottom: !_follow && _transcript != null
                      ? AppSpacing.spacing16
                      : -64,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Material(
                      color: AppColors.leafGreen,
                      shape: const StadiumBorder(),
                      elevation: 4,
                      shadowColor: Colors.black38,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: _followAgain,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing16,
                            vertical: AppSpacing.spacing8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.my_location_rounded,
                                size: 18,
                                color: AppColors.libraryGreen,
                              ),
                              const SizedBox(width: AppSpacing.spacing8),
                              Text(
                                libraryTabText('follow_along'),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.libraryGreen,
                                  fontWeight: FontWeight.w700,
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
      color: _dark ? AppColors.textPrimaryDark : AppColors.textPrimary,
    );

    final Widget heading = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing24),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing12,
              vertical: AppSpacing.spacing4,
            ),
            decoration: BoxDecoration(
              color: _dark ? AppColors.surfaceDark : AppColors.primary50,
              borderRadius: BorderRadius.circular(AppRadius.radius20),
            ),
            child: Text(
              '${_index + 1} / ${_chapters.length}',
              textDirection: TextDirection.ltr,
              style: AppTextStyles.caption.copyWith(
                color: _accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.spacing12),
          Text(
            _chapters.isEmpty ? '' : _chapters[_index].title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(
              color: _dark ? AppColors.textPrimaryDark : AppColors.libraryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing12),
          Container(
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.leafGreen,
              borderRadius: BorderRadius.circular(2),
            ),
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
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.spacing12),
              child: Icon(
                Icons.headphones_rounded,
                size: 40,
                color: _dark ? AppColors.primary300 : AppColors.primary400,
              ),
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
            padding: const EdgeInsets.only(bottom: AppSpacing.spacing12),
            child: _Paragraph(
              transcript: t,
              range: t.paragraphs[p],
              current: _word,
              style: body,
              dark: _dark,
              onSeek: _seekTo,
            ),
          ),
        );
      }
      children.add(const SizedBox(height: 200));
    } else if (_noTranscript.contains(_index)) {
      children.add(message(libraryTabText('no_text')));
    } else {
      children.add(message(libraryTabText('loading_text'), spinner: true));
    }

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(20, 28, 24, 0),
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
    const Color light = Colors.white;
    final Color soft = Colors.white.withValues(alpha: 0.7);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.spacing20,
        AppSpacing.spacing16,
        AppSpacing.spacing20,
        AppSpacing.spacing8,
      ),
      decoration: BoxDecoration(
        color: _bar,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.radius28),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey<String>('$_index-$_failed'),
                      child: Text(
                        _failed
                            ? libraryTabText('audio_failed')
                            : (_chapters.isEmpty
                                  ? ''
                                  : _chapters[_index].title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: _failed ? const Color(0xFFFFB4AB) : light,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing8),
                _speedControl(),
              ],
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
                      color: soft,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    );
                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: <Widget>[
                          Text(formatDuration(pos.inSeconds), style: time),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4,
                                activeTrackColor: AppColors.leafGreen,
                                inactiveTrackColor: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                thumbColor: Colors.white,
                                overlayColor: AppColors.leafGreen.withValues(
                                  alpha: 0.2,
                                ),
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 7,
                                ),
                              ),
                              child: Slider(
                                value: value,
                                max: max <= 0 ? 1 : max,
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
                    iconSize: 30,
                    color: light,
                    disabledColor: Colors.white24,
                    onPressed: _index > 0 ? () => _play(_index - 1) : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  IconButton(
                    iconSize: 28,
                    color: soft,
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
                            width: 66,
                            height: 66,
                            decoration: BoxDecoration(
                              color: AppColors.leafGreen,
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppColors.leafGreen.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: busy
                                ? const Padding(
                                    padding: EdgeInsets.all(21),
                                    child: CircularProgressIndicator(
                                      color: AppColors.libraryGreen,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : IconButton(
                                    iconSize: 38,
                                    color: AppColors.libraryGreen,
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
                    iconSize: 28,
                    color: soft,
                    onPressed: () => _player.seek(
                      _player.position + const Duration(seconds: 30),
                    ),
                    icon: const Icon(Icons.forward_30_rounded),
                  ),
                  IconButton(
                    iconSize: 30,
                    color: light,
                    disabledColor: Colors.white24,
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

  /// "− 1.25× +": steps the reading speed between 0.5× and 2×.
  Widget _speedControl() {
    final List<double> all = AudiobookProgressStore.speeds;
    final String label =
        '${_speed.toString().replaceFirst(RegExp(r'\.0$'), '')}×';
    Widget step(IconData icon, int direction) {
      final int next = all.indexOf(_speed) + direction;
      final bool enabled = next >= 0 && next < all.length;
      return InkResponse(
        radius: 18,
        onTap: enabled ? () => _stepSpeed(direction) : null,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? Colors.white : Colors.white24,
          ),
        ),
      );
    }

    return Tooltip(
      message: libraryTabText('speed'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.radius20),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              step(Icons.remove_rounded, -1),
              SizedBox(
                width: 46,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (Widget child, Animation<double> a) =>
                      ScaleTransition(scale: a, child: child),
                  child: Text(
                    label,
                    key: ValueKey<double>(_speed),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.leafGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              step(Icons.add_rounded, 1),
            ],
          ),
        ),
      ),
    );
  }

  void _showChapters() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: _dark ? AppColors.cardDark : AppColors.card,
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
    required this.dark,
    required this.onSeek,
  });

  final ChapterTranscript transcript;
  final (int, int) range;
  final ValueNotifier<int> current;
  final TextStyle style;
  final bool dark;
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
      (int i) =>
          TapGestureRecognizer()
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
    final bool dark = widget.dark;

    // Read words fade to a soft green, the spoken word sits on a leaf-green
    // marker, and words still to come keep the full text colour.
    final TextStyle read = widget.style.copyWith(
      color: dark ? AppColors.primary400 : AppColors.primary700,
    );
    final TextStyle unread = widget.style;
    final TextStyle now = widget.style.copyWith(
      color: AppColors.libraryGreen,
      background: Paint()
        ..color = dark ? AppColors.primary400 : AppColors.primary300,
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
      if (i < b - 1) {
        spans.add(TextSpan(text: ' ', style: i < _state ? read : unread));
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: active
            ? (dark
                  ? AppColors.surfaceDark
                  : AppColors.primary50.withValues(alpha: 0.7))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: BorderDirectional(
          start: BorderSide(
            color: active ? AppColors.leafGreen : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: Text.rich(TextSpan(children: spans)),
    );
  }
}
