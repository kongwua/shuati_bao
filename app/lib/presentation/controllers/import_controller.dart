import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/import_service.dart';

final importControllerProvider =
    StateNotifierProvider<ImportController, AsyncValue<ImportResult?>>(
  (ref) => ImportController(),
);

class ImportController extends StateNotifier<AsyncValue<ImportResult?>> {
  ImportController({ImportService? service})
      : _service = service ?? ImportService(),
        super(const AsyncValue.data(null));

  final ImportService _service;

  Future<void> pickAndImport() async {
    state = const AsyncValue.loading();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
      );
      if (result == null || result.files.single.path == null) {
        state = const AsyncValue.data(null);
        return;
      }
      final filePath = result.files.single.path!;
      final importResult = await _service.importFromFile(filePath);
      state = AsyncValue.data(importResult);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}
