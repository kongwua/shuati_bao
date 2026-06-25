import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/question_filters.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/user_state_repository.dart';
import '../../domain/enums/question_type.dart';
import '../../domain/models/question.dart';
import '../../domain/scoring/scoring_engine.dart';

class MockExamArgs {
  final int bankId;
  final List<QuestionType> types;
  final int count;
  final int durationMinutes;

  const MockExamArgs({
    required this.bankId,
    required this.types,
    required this.count,
    required this.durationMinutes,
  });
}

class MockExamResult {
  final int totalQuestions;
  final int answeredCount;
  final int correctCount;
  final int wrongCount;
  final double totalScore;
  final double obtainedScore;
  final int elapsedSeconds;
  final Map<int, bool?> perQuestion;

  const MockExamResult({
    required this.totalQuestions,
    required this.answeredCount,
    required this.correctCount,
    required this.wrongCount,
    required this.totalScore,
    required this.obtainedScore,
    required this.elapsedSeconds,
    required this.perQuestion,
  });
}

class MockExamState {
  final List<Question> questions;
  final int currentIndex;
  final Map<int, String> answers;
  final int remainingSeconds;
  final int elapsedSeconds;
  final bool isFinished;
  final bool isLoading;
  final String? error;

  const MockExamState({
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const {},
    this.remainingSeconds = 0,
    this.elapsedSeconds = 0,
    this.isFinished = false,
    this.isLoading = true,
    this.error,
  });

  MockExamState copyWith({
    List<Question>? questions,
    int? currentIndex,
    Map<int, String>? answers,
    int? remainingSeconds,
    int? elapsedSeconds,
    bool? isFinished,
    bool? isLoading,
    String? error,
  }) {
    return MockExamState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isFinished: isFinished ?? this.isFinished,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  Question? get currentQuestion =>
      questions.isEmpty ? null : questions[currentIndex];
}

final mockExamControllerProvider =
    StateNotifierProvider.family<MockExamController, MockExamState, MockExamArgs>(
  (ref, args) => MockExamController(args)..load(),
);

class MockExamController extends StateNotifier<MockExamState> {
  MockExamController(
    this.args, {
    QuestionRepository? questionRepo,
    UserStateRepository? userRepo,
  })  : _questionRepo = questionRepo ?? QuestionRepository(),
        _userRepo = userRepo ?? UserStateRepository(),
        super(const MockExamState());

  final MockExamArgs args;
  final QuestionRepository _questionRepo;
  final UserStateRepository _userRepo;
  Timer? _timer;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final selected = <Question>[];
      for (final type in args.types) {
        final subset = await _questionRepo.getRandomQuestions(
          args.bankId,
          type: type,
          limit: args.count,
        );
        selected.addAll(subset);
      }
      final shuffled = QuestionFilters.shuffle(selected).take(args.count).toList();
      if (shuffled.isEmpty) {
        state = state.copyWith(isLoading: false, error: '没有符合考试条件的题目');
        return;
      }
      final totalSeconds = args.durationMinutes * 60;
      state = state.copyWith(
        questions: shuffled,
        remainingSeconds: totalSeconds,
        isLoading: false,
      );
      _startTimer();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isFinished) return;
      final nextRemaining = state.remainingSeconds - 1;
      final nextElapsed = state.elapsedSeconds + 1;
      state = state.copyWith(
        remainingSeconds: nextRemaining,
        elapsedSeconds: nextElapsed,
      );
      if (nextRemaining <= 0) {
        submit();
      }
    });
  }

  void answer(String value) {
    final question = state.currentQuestion;
    if (question == null || state.isFinished) return;
    final updated = Map<int, String>.of(state.answers);
    updated[question.id!] = value;
    state = state.copyWith(answers: updated);
  }

  void moveTo(int index) {
    if (index < 0 || index >= state.questions.length) return;
    state = state.copyWith(currentIndex: index);
  }

  void next() => moveTo(state.currentIndex + 1);
  void previous() => moveTo(state.currentIndex - 1);

  Future<MockExamResult> submit() async {
    _timer?.cancel();
    if (state.isFinished) {
      return _buildResult();
    }
    final perQuestion = <int, bool?>{};
    int correct = 0;
    int wrong = 0;
    double obtained = 0;
    const pointsPerQuestion = 1.0;

    for (final q in state.questions) {
      final answer = state.answers[q.id];
      if (answer == null || answer.isEmpty) {
        perQuestion[q.id!] = null;
        continue;
      }
      final result = ScoringEngine.evaluate(q, answer, pointsPerQuestion);
      perQuestion[q.id!] = result.isCorrect;
      if (result.isCorrect) {
        correct++;
        obtained += result.score;
      } else {
        wrong++;
      }

      final isObjective = q.type != QuestionType.shortAnswer &&
          q.type != QuestionType.readingPassage;
      if (isObjective) {
        await _userRepo.recordAnswer(
          questionId: q.id!,
          answer: answer,
          isCorrect: result.isCorrect,
          incrementWrongCount: !result.isCorrect,
        );
      }
    }

    state = state.copyWith(isFinished: true);
    return MockExamResult(
      totalQuestions: state.questions.length,
      answeredCount: state.answers.length,
      correctCount: correct,
      wrongCount: wrong,
      totalScore: state.questions.length * pointsPerQuestion,
      obtainedScore: obtained,
      elapsedSeconds: state.elapsedSeconds,
      perQuestion: perQuestion,
    );
  }

  MockExamResult _buildResult() {
    final perQuestion = <int, bool?>{};
    int correct = 0;
    int wrong = 0;
    double obtained = 0;
    for (final q in state.questions) {
      final answer = state.answers[q.id];
      if (answer == null || answer.isEmpty) {
        perQuestion[q.id!] = null;
      } else {
        final result = ScoringEngine.evaluate(q, answer, 1.0);
        perQuestion[q.id!] = result.isCorrect;
        if (result.isCorrect) {
          correct++;
          obtained += result.score;
        } else {
          wrong++;
        }
      }
    }
    return MockExamResult(
      totalQuestions: state.questions.length,
      answeredCount: state.answers.length,
      correctCount: correct,
      wrongCount: wrong,
      totalScore: state.questions.length * 1.0,
      obtainedScore: obtained,
      elapsedSeconds: state.elapsedSeconds,
      perQuestion: perQuestion,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
