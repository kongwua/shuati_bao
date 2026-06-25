import 'dart:math';

import '../domain/enums/question_type.dart';
import '../domain/models/question.dart';

class QuestionFilters {
  static List<Question> byType(List<Question> questions, QuestionType type) {
    return questions.where((q) => q.type == type).toList();
  }

  static List<Question> excludeReadingSub(List<Question> questions) {
    return questions.where((q) => q.type != QuestionType.readingSub).toList();
  }

  static List<Question> shuffle(List<Question> questions, {Random? random}) {
    final copy = List<Question>.of(questions);
    copy.shuffle(random);
    return copy;
  }

  static List<Question> take(List<Question> questions, int count) {
    return questions.take(count).toList();
  }
}
