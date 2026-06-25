import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/question_repository.dart';
import '../../data/repositories/user_state_repository.dart';
import '../../domain/enums/question_type.dart';

class BankStats {
  final int total;
  final Map<QuestionType, int> typeCounts;
  final int favoriteCount;
  final int wrongCount;

  const BankStats({
    required this.total,
    required this.typeCounts,
    required this.favoriteCount,
    required this.wrongCount,
  });
}

final bankDetailControllerProvider = StateNotifierProvider.family<
    BankDetailController, AsyncValue<BankStats>, int>(
  (ref, bankId) => BankDetailController(bankId)..load(),
);

class BankDetailController extends StateNotifier<AsyncValue<BankStats>> {
  BankDetailController(
    this.bankId, {
    QuestionRepository? questionRepo,
    UserStateRepository? userRepo,
  })  : _questionRepo = questionRepo ?? QuestionRepository(),
        _userRepo = userRepo ?? UserStateRepository(),
        super(const AsyncValue.loading());

  final int bankId;
  final QuestionRepository _questionRepo;
  final UserStateRepository _userRepo;

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final typeCounts = await _questionRepo.countByType(bankId);
      final total = typeCounts.values.fold(0, (a, b) => a + b);
      final favoriteIds = await _userRepo.getFavoriteQuestionIds(bankId);
      final wrongIds = await _userRepo.getWrongQuestionIds(bankId);
      state = AsyncValue.data(BankStats(
        total: total,
        typeCounts: typeCounts,
        favoriteCount: favoriteIds.length,
        wrongCount: wrongIds.length,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
