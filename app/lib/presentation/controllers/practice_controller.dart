import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/question_filters.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/user_state_repository.dart';
import '../../domain/enums/question_type.dart';
import '../../domain/enums/session_mode.dart';
import '../../domain/models/question.dart';
import '../../domain/scoring/scoring_engine.dart';

class PracticeArgs {
  final int bankId;
  final SessionMode mode;
  final Map<String, dynamic> config;

  const PracticeArgs({
    required this.bankId,
    required this.mode,
    this.config = const {},
  });
}

class PracticeState {
  final List<Question> questions;
  final int currentIndex;
  final Map<int, String> answers;
  final Map<int, bool?> results;
  final bool showExplanation;
  final bool isFavorite;
  final bool isLoading;
  final String? error;

  const PracticeState({
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const {},
    this.results = const {},
    this.showExplanation = false,
    this.isFavorite = false,
    this.isLoading = true,
    this.error,
  });

  PracticeState copyWith({
    List<Question>? questions,
    int? currentIndex,
    Map<int, String>? answers,
    Map<int, bool?>? results,
    bool? showExplanation,
    bool? isFavorite,
    bool? isLoading,
    String? error,
  }) {
    return PracticeState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      results: results ?? this.results,
      showExplanation: showExplanation ?? this.showExplanation,
      isFavorite: isFavorite ?? this.isFavorite,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  Question? get currentQuestion =>
      questions.isEmpty ? null : questions[currentIndex];
}

final practiceControllerProvider =
    StateNotifierProvider.family<PracticeController, PracticeState, PracticeArgs>(
  (ref, args) => PracticeController(args)..load(),
);

class PracticeController extends StateNotifier<PracticeState> {
  PracticeController(
    this.args, {
    QuestionRepository? questionRepo,
    UserStateRepository? userRepo,
  })  : _questionRepo = questionRepo ?? QuestionRepository(),
        _userRepo = userRepo ?? UserStateRepository(),
        super(const PracticeState());

  final PracticeArgs args;
  final QuestionRepository _questionRepo;
  final UserStateRepository _userRepo;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final questions = await _loadQuestions();
      if (questions.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          error: '该题库下没有符合练习条件的题目',
        );
        return;
      }
      final favorite = await _loadFavorite(questions.first.id!);
      state = state.copyWith(
        questions: questions,
        currentIndex: 0,
        isLoading: false,
        isFavorite: favorite,
      );
    } catch (e, st) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<List<Question>> _loadQuestions() async {
    switch (args.mode) {
      case SessionMode.sequential:
        return _questionRepo.getByBankId(args.bankId);
      case SessionMode.byType:
        final type = QuestionType.fromValue(args.config['type'] as String);
        return _questionRepo.getByBankId(args.bankId, type: type);
      case SessionMode.random:
        final types = (args.config['types'] as List<dynamic>?)
                ?.map((t) => QuestionType.fromValue(t as String))
                .toList() ??
            [];
        final count = args.config['count'] as int? ?? 10;
        final selected = <Question>[];
        for (final type in types) {
          final subset = await _questionRepo.getRandomQuestions(
            args.bankId,
            type: type,
            limit: count,
          );
          selected.addAll(subset);
        }
        final shuffled = QuestionFilters.shuffle(selected);
        return shuffled.take(count).toList();
      case SessionMode.favorite:
        final ids = await _userRepo.getFavoriteQuestionIds(args.bankId);
        return _questionRepo.getByIds(ids);
      case SessionMode.wrongBook:
        final ids = await _userRepo.getWrongQuestionIds(args.bankId);
        return _questionRepo.getByIds(ids);
      default:
        return _questionRepo.getByBankId(args.bankId);
    }
  }

  Future<bool> _loadFavorite(int questionId) async {
    final userState = await _userRepo.get(questionId);
    return userState?.isFavorite ?? false;
  }

  Future<void> answer(String value) async {
    final question = state.currentQuestion;
    if (question == null) return;

    final updatedAnswers = Map<int, String>.of(state.answers);
    updatedAnswers[question.id!] = value;

    final result = ScoringEngine.evaluate(question, value, 1.0);
    final updatedResults = Map<int, bool?>.of(state.results);
    updatedResults[question.id!] = result.isCorrect;

    final isObjective = question.type != QuestionType.shortAnswer &&
        question.type != QuestionType.readingPassage;

    await _userRepo.recordAnswer(
      questionId: question.id!,
      answer: value,
      isCorrect: isObjective ? result.isCorrect : null,
      incrementWrongCount: isObjective && !result.isCorrect,
    );

    state = state.copyWith(
      answers: updatedAnswers,
      results: updatedResults,
      showExplanation: isObjective,
    );
  }

  Future<void> toggleFavorite() async {
    final question = state.currentQuestion;
    if (question == null) return;

    final newValue = !state.isFavorite;
    await _userRepo.setFavorite(question.id!, newValue);
    state = state.copyWith(isFavorite: newValue);
  }

  Future<void> moveTo(int index) async {
    if (index < 0 || index >= state.questions.length) return;
    final question = state.questions[index];
    final favorite = await _loadFavorite(question.id!);
    state = state.copyWith(
      currentIndex: index,
      isFavorite: favorite,
      showExplanation: state.results[question.id!] != null,
    );
  }

  Future<void> next() async => moveTo(state.currentIndex + 1);
  Future<void> previous() async => moveTo(state.currentIndex - 1);

  void toggleExplanation() {
    state = state.copyWith(showExplanation: !state.showExplanation);
  }

  Future<void> resetWrongCountForCurrent() async {
    final question = state.currentQuestion;
    if (question == null) return;
    await _userRepo.resetWrongCount(question.id!);
  }
}
