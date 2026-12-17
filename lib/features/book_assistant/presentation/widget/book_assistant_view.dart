import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/shared.dart';
import '../../../home/home.dart';
import '../../domain/entities/assistant_book.dart';
import '../logic/book_assistant_bloc.dart';
import 'assistant_answer_card.dart';
import 'assistant_book_picker_sheet.dart';
import 'assistant_composer.dart';
import 'assistant_prompt_chips.dart';
import 'assistant_selected_books.dart';
import 'assistant_sparkle.dart';

class BookAssistantView extends StatefulWidget {
  const BookAssistantView({super.key});

  @override
  State<BookAssistantView> createState() => _BookAssistantViewState();
}

class _BookAssistantViewState extends State<BookAssistantView> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color background = context.appBackground;
    final Brightness overlayBrightness = context.isDark
        ? Brightness.light
        : Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: background,
        statusBarIconBrightness: overlayBrightness,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: overlayBrightness,
      ),
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1)),
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: background,
          endDrawer: const _AssistantHistoryDrawer(),
          bottomNavigationBar: HomeBottomNav(
            currentIndex: 3,
            onTap: (_, String route) {
              if (route != AppRoutes.bookAssistant) context.goTo(route);
            },
          ),
          appBar: HomeAppBar(
            isGuest: false,
            extraActions: <Widget>[
              IconButton(
                key: const Key('assistant_history_button'),
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                icon: Icon(
                  Icons.history_rounded,
                  color: context.isDark
                      ? AppColors.primary300
                      : AppColors.libraryGreen,
                ),
              ),
            ],
          ),
          body: BlocBuilder<BookAssistantBloc, BookAssistantState>(
            builder: (BuildContext context, BookAssistantState state) {
              if (state is BookAssistantLoading ||
                  state is BookAssistantInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary600),
                );
              }

              if (state is BookAssistantFailure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.error500,
                      ),
                    ),
                  ),
                );
              }

              if (state is! BookAssistantLoaded) {
                return const SizedBox.shrink();
              }

              return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double scale = constraints.compactFeatureScale;
                  final double horizontal = (constraints.maxWidth * 0.058)
                      .clamp(22.0, 28.0);
                  final double topPadding = (constraints.maxHeight * 0.04)
                      .clamp(20.0, 34.0);

                  return SafeArea(
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        horizontal,
                        topPadding,
                        horizontal,
                        10 * scale,
                      ),
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: _AssistantMainContent(
                              state: state,
                              scale: scale,
                              onPromptSelected: (String prompt) {
                                context.read<BookAssistantBloc>().add(
                                  BookAssistantPromptSelected(prompt),
                                );
                              },
                            ),
                          ),
                          AssistantSelectedBooks(
                            books: state.selectedBooks,
                            scale: scale,
                          ),
                          if (state.selectedBooks.isNotEmpty)
                            SizedBox(height: 8 * scale),
                          AssistantComposer(
                            controller: _controller,
                            scale: scale,
                            onSubmit: _submitQuestion,
                            onPickBooks: () => _showBookPicker(state),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _submitQuestion(String value) {
    context.read<BookAssistantBloc>().add(
      BookAssistantQuestionSubmitted(value),
    );
    _controller.clear();
  }

  void _showBookPicker(BookAssistantLoaded state) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appCard,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetContext) {
        return BlocProvider<BookAssistantBloc>.value(
          value: context.read<BookAssistantBloc>(),
          child: BlocBuilder<BookAssistantBloc, BookAssistantState>(
            builder: (BuildContext context, BookAssistantState sheetState) {
              final BookAssistantLoaded current =
                  sheetState is BookAssistantLoaded ? sheetState : state;

              return AssistantBookPickerSheet(
                books: current.books,
                selectedBooks: current.selectedBooks,
                onBookToggled: (AssistantBook book) {
                  context.read<BookAssistantBloc>().add(
                    BookAssistantBookToggled(book),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _AssistantMainContent extends StatelessWidget {
  const _AssistantMainContent({
    required this.state,
    required this.scale,
    required this.onPromptSelected,
  });

  final BookAssistantLoaded state;
  final double scale;
  final ValueChanged<String> onPromptSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child:
          state.response == null &&
              state.pendingQuestion == null &&
              !state.isAnswering
          ? _AssistantEmptyContent(
              scale: scale,
              onPromptSelected: onPromptSelected,
            )
          : _AssistantAnswerContent(
              state: state,
              scale: scale,
              onPromptSelected: onPromptSelected,
            ),
    );
  }
}

class _AssistantEmptyContent extends StatelessWidget {
  const _AssistantEmptyContent({
    required this.scale,
    required this.onPromptSelected,
  });

  final double scale;
  final ValueChanged<String> onPromptSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: <Widget>[
          SizedBox(height: 8 * scale),
          AssistantSparkle(scale: scale),
          SizedBox(height: 8 * scale),
          AppEntrance(
            child: Text(
              'assistant.empty_title'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Thmanyah Serif Display',
                fontSize: 28 * scale,
                fontWeight: FontWeight.w500,
                height: 1.2,
                color: context.isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.libraryGreen,
              ),
            ),
          ),
          SizedBox(height: 8 * scale),
          AppEntrance(
            index: 1,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12 * scale),
              child: Text(
                'assistant.empty_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: context.appTextSecondary,
                  fontSize: 15 * scale,
                  height: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: 24 * scale),
          AssistantPromptChips(
            scale: scale,
            onPromptSelected: onPromptSelected,
          ),
        ],
      ),
    );
  }
}

class _AssistantAnswerContent extends StatelessWidget {
  const _AssistantAnswerContent({
    required this.state,
    required this.scale,
    required this.onPromptSelected,
  });

  final BookAssistantLoaded state;
  final double scale;
  final ValueChanged<String> onPromptSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(top: 18 * scale, bottom: 16 * scale),
      physics: const BouncingScrollPhysics(),
      children: <Widget>[
        _UserMessageBubble(
          question: state.pendingQuestion ?? state.response?.question ?? '',
          scale: scale,
        ),
        SizedBox(height: 20 * scale),
        if (state.isAnswering)
          _ThinkingRow(scale: scale)
        else if (state.response != null)
          AppEntrance(
            child: AssistantAnswerCard(response: state.response!, scale: scale),
          )
        else if (state.errorMessage != null)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14 * scale),
            decoration: BoxDecoration(
              color: AppColors.error500.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12 * scale),
              border: Border.all(
                color: AppColors.error500.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              state.errorMessage!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.error500,
                fontSize: 13 * scale,
              ),
            ),
          ),
      ],
    );
  }
}

class _UserMessageBubble extends StatelessWidget {
  const _UserMessageBubble({required this.question, required this.scale});

  final String question;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final Radius r = Radius.circular(20 * scale);
    return AppEntrance(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * scale,
              vertical: 12 * scale,
            ),
            decoration: BoxDecoration(
              color: context.isDark
                  ? AppColors.primary700
                  : AppColors.primary600,
              borderRadius: BorderRadiusDirectional.only(
                topStart: r,
                bottomStart: r,
                bottomEnd: r,
                topEnd: Radius.circular(6 * scale),
              ),
            ),
            child: Text(
              question,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 15 * scale,
                height: 1.45,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown while the answer is on its way: the orb quickens and three dots
/// rise in turn.
class _ThinkingRow extends StatefulWidget {
  const _ThinkingRow({required this.scale});

  final double scale;

  @override
  State<_ThinkingRow> createState() => _ThinkingRowState();
}

class _ThinkingRowState extends State<_ThinkingRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double scale = widget.scale;
    return Row(
      children: <Widget>[
        AssistantSparkle(scale: scale, size: 40, active: true),
        SizedBox(width: 6 * scale),
        Text(
          'assistant.thinking'.tr(),
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.appTextSecondary,
            fontSize: 14 * scale,
          ),
        ),
        SizedBox(width: 6 * scale),
        AnimatedBuilder(
          animation: _c,
          builder: (BuildContext context, _) => Row(
            children: List<Widget>.generate(3, (int i) {
              final double phase = (_c.value - i * 0.18) % 1;
              final double lift = phase < 0.4
                  ? Curves.easeOut.transform(phase / 0.4)
                  : 1 -
                        Curves.easeIn.transform(
                          ((phase - 0.4) / 0.6).clamp(0, 1),
                        );
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 2 * scale),
                child: Transform.translate(
                  offset: Offset(0, -4 * scale * lift),
                  child: Container(
                    width: 6 * scale,
                    height: 6 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        AppColors.primary300,
                        AppColors.gold,
                        lift,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AssistantHistoryDrawer extends StatelessWidget {
  const _AssistantHistoryDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 289,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'History',
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.primary900,
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _HistoryAction(
                    icon: Icons.menu_book_outlined,
                    label: 'Convert\nbook',
                  ),
                  _HistoryAction(
                    icon: Icons.search_outlined,
                    label: 'Search\nbook',
                  ),
                  _HistoryAction(
                    icon: Icons.account_tree_outlined,
                    label: 'Learn\nflow',
                  ),
                  _HistoryAction(
                    icon: Icons.translate_outlined,
                    label: 'Translate\ntext',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const _HistorySection(
                label: 'Today',
                items: <String>[
                  'English Learning book',
                  'Summarize Home Notes Book',
                  'Translate Global English Cour...',
                ],
              ),
              const SizedBox(height: 16),
              const _HistorySection(
                label: 'Yesterday',
                items: <String>['Review Ahmed Khaled writer'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryAction extends StatelessWidget {
  const _HistoryAction({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: AppColors.primary50,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24, color: AppColors.primary900),
      ),
      const SizedBox(height: 10),
      Text(
        label,
        textAlign: TextAlign.center,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primary900,
          fontSize: 12,
        ),
      ),
    ],
  );
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.label, required this.items});
  final String label;
  final List<String> items;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primary700,
          fontSize: 12,
        ),
      ),
      const SizedBox(height: 8),
      ...items.map(
        (String item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            item,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary900,
              fontSize: 16,
            ),
          ),
        ),
      ),
    ],
  );
}
