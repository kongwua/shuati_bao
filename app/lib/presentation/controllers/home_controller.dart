import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/question_bank_repository.dart';
import '../../domain/models/question_bank.dart';

final homeControllerProvider =
    StateNotifierProvider<HomeController, AsyncValue<List<QuestionBank>>>(
  (ref) => HomeController()..load(),
);

class HomeController extends StateNotifier<AsyncValue<List<QuestionBank>>> {
  HomeController({QuestionBankRepository? repo})
      : _repo = repo ?? QuestionBankRepository(),
        super(const AsyncValue.loading());

  final QuestionBankRepository _repo;

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final banks = await _repo.getAll();
      state = AsyncValue.data(banks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> delete(int id) async {
    try {
      await _repo.delete(id);
      await load();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> rename(int id, String newName) async {
    try {
      await _repo.rename(id, newName);
      await load();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
