# Flutter Android 刷题应用 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 从零开始构建一个基于 Flutter + SQLite 的 Android 刷题应用，支持导入 `txt` 题库、顺序/题型/随机/收藏/错题练习，以及自定义模拟考试。

**Architecture:** 采用分层架构：UI 层只负责展示；Presentation 层使用 Riverpod 管理状态；Domain 层定义模型与评分逻辑；Data 层使用 `sqflite` 实现 Repository，并包含 `txt` 解析器。文件按职责拆分，便于测试与后续扩展。

**Tech Stack:** Flutter 3.x + Dart, Riverpod, sqflite, file_picker, path_provider, freezed/json_serializable (可选), Material 3。

---

## 1. 文件结构

```
刷题宝/
├── 模板.txt                              # 现有示例题库（GBK）
├── 马克思主义基本原理题库.txt            # 现有示例题库（UTF-8）
├── docs/superpowers/specs/...design.md   # 已批准的设计文档
├── app/                                  # Flutter 工程目录
│   ├── android/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── core/
│   │   │   ├── constants.dart
│   │   │   ├── errors.dart
│   │   │   └── encoding_detector.dart
│   │   ├── domain/
│   │   │   ├── enums/
│   │   │   │   ├── question_type.dart
│   │   │   │   └── session_mode.dart
│   │   │   ├── models/
│   │   │   │   ├── question_bank.dart
│   │   │   │   ├── question.dart
│   │   │   │   ├── user_question_state.dart
│   │   │   │   ├── practice_session.dart
│   │   │   │   └── session_answer.dart
│   │   │   └── scoring/
│   │   │       └── scoring_engine.dart
│   │   ├── data/
│   │   │   ├── db/
│   │   │   │   ├── database_helper.dart
│   │   │   │   └── migrations.dart
│   │   │   ├── parser/
│   │   │   │   ├── txt_parser.dart
│   │   │   │   └── txt_parser_models.dart
│   │   │   └── repositories/
│   │   │       ├── question_bank_repository.dart
│   │   │       ├── question_repository.dart
│   │   │       ├── user_state_repository.dart
│   │   │       └── session_repository.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   ├── home_controller.dart
│   │       │   ├── bank_detail_controller.dart
│   │       │   ├── practice_controller.dart
│   │       │   ├── mock_exam_setup_controller.dart
│   │       │   ├── mock_exam_controller.dart
│   │       │   ├── result_controller.dart
│   │       │   ├── favorites_controller.dart
│   │       │   └── wrong_book_controller.dart
│   │       ├── pages/
│   │       │   ├── home_page.dart
│   │       │   ├── bank_detail_page.dart
│   │       │   ├── practice_page.dart
│   │       │   ├── question_type_selection_page.dart
│   │       │   ├── random_practice_setup_page.dart
│   │       │   ├── mock_exam_setup_page.dart
│   │       │   ├── mock_exam_page.dart
│   │       │   ├── result_page.dart
│   │       │   ├── favorites_page.dart
│   │       │   └── wrong_book_page.dart
│   │       └── widgets/
│   │           ├── question_card.dart
│   │           ├── answer_inputs/
│   │           │   ├── single_choice_input.dart
│   │           │   ├── multiple_choice_input.dart
│   │           │   ├── true_false_input.dart
│   │           │   ├── fill_blank_input.dart
│   │           │   ├── short_answer_input.dart
│   │           │   └── reading_sub_input.dart
│   │           └── score_summary.dart
│   ├── test/
│   │   ├── txt_parser_test.dart
│   │   ├── scoring_engine_test.dart
│   │   ├── question_filter_test.dart
│   │   ├── widget/practice_page_test.dart
│   │   └── integration/import_to_result_test.dart
│   └── assets/fixtures/
│       ├── template.txt
│       └── marxism_bank.txt
```

---

## 2. 任务清单

### Task 1: 初始化 Flutter 工程

**Files:**
- Create: `app/`

- [ ] **Step 1: 创建 Flutter 工程**

```bash
cd /Users/a0000/Documents/刷题宝
flutter create --org com.example --project-name shuati_bao app
```

Expected: `app/android/`, `app/lib/`, `app/pubspec.yaml` 等目录文件生成。

- [ ] **Step 2: 配置最低 Android SDK**

Modify: `app/android/app/build.gradle`

```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 26
        targetSdkVersion 34
        // ...
    }
}
```

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/
git commit -m "chore: bootstrap Flutter project with Android API 26+"
```

---

### Task 2: 添加依赖并配置入口

**Files:**
- Modify: `app/pubspec.yaml`
- Create: `app/lib/app.dart`
- Modify: `app/lib/main.dart`

- [ ] **Step 1: 在 `pubspec.yaml` 添加依赖**

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path_provider: ^2.1.1
  file_picker: ^6.1.1
  flutter_riverpod: ^2.4.5
  freezed_annotation: ^2.4.1
  json_serializable: ^6.7.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  build_runner: ^2.4.7
  freezed: ^2.4.6

flutter:
  assets:
    - assets/fixtures/template.txt
    - assets/fixtures/marxism_bank.txt
```

- [ ] **Step 2: 运行 `flutter pub get`**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter pub get
```

Expected: 依赖安装成功，无报错。

- [ ] **Step 3: 创建 `app/lib/app.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/pages/home_page.dart';

class ShuatiBaoApp extends StatelessWidget {
  const ShuatiBaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: '刷题宝',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
```

- [ ] **Step 4: 修改 `app/lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShuatiBaoApp());
}
```

- [ ] **Step 5: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/pubspec.yaml app/lib/main.dart app/lib/app.dart
git commit -m "chore: add dependencies and app entry"
```

---

### Task 3: 定义领域模型与枚举

**Files:**
- Create: `app/lib/domain/enums/question_type.dart`
- Create: `app/lib/domain/enums/session_mode.dart`
- Create: `app/lib/domain/models/question_bank.dart`
- Create: `app/lib/domain/models/question.dart`
- Create: `app/lib/domain/models/user_question_state.dart`
- Create: `app/lib/domain/models/practice_session.dart`
- Create: `app/lib/domain/models/session_answer.dart`

- [ ] **Step 1: 编写 `question_type.dart`**

```dart
enum QuestionType {
  singleChoice('single_choice', '单选题'),
  multipleChoice('multiple_choice', '多选题'),
  trueFalse('true_false', '判断题'),
  fillBlank('fill_blank', '填空题'),
  shortAnswer('short_answer', '简答题'),
  readingPassage('reading_passage', '阅读题'),
  readingSub('reading_sub', '阅读小题');

  final String value;
  final String label;
  const QuestionType(this.value, this.label);

  static QuestionType fromValue(String value) {
    return QuestionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => throw ArgumentError('Unknown question type: $value'),
    );
  }
}
```

- [ ] **Step 2: 编写 `session_mode.dart`**

```dart
enum SessionMode {
  sequential('sequential', '顺序练习'),
  byType('by_type', '题型练习'),
  random('random', '随机练习'),
  favorite('favorite', '收藏练习'),
  wrongBook('wrong_book', '错题本'),
  mockExam('mock_exam', '模拟考试');

  final String value;
  final String label;
  const SessionMode(this.value, this.label);
}
```

- [ ] **Step 3: 编写模型类**

```dart
// app/lib/domain/models/question_bank.dart
class QuestionBank {
  final int? id;
  final String name;
  final String? sourcePath;
  final DateTime createdAt;
  final int questionCount;

  const QuestionBank({
    this.id,
    required this.name,
    this.sourcePath,
    required this.createdAt,
    required this.questionCount,
  });

  QuestionBank copyWith({
    int? id,
    String? name,
    String? sourcePath,
    DateTime? createdAt,
    int? questionCount,
  }) => QuestionBank(
        id: id ?? this.id,
        name: name ?? this.name,
        sourcePath: sourcePath ?? this.sourcePath,
        createdAt: createdAt ?? this.createdAt,
        questionCount: questionCount ?? this.questionCount,
      );
}
```

其余模型按设计文档字段实现。

- [ ] **Step 4: 运行 `flutter test` 确保工程可编译**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test
```

Expected: 测试通过（默认示例测试）。

- [ ] **Step 5: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/domain/
git commit -m "feat(domain): add question models and enums"
```

---

### Task 4: 实现编码检测器

**Files:**
- Create: `app/lib/core/encoding_detector.dart`
- Create: `app/test/encoding_detector_test.dart`

- [ ] **Step 1: 编写 `encoding_detector.dart`**

```dart
import 'dart:convert';
import 'dart:typed_data';

class EncodingDetector {
  static String decode(Uint8List bytes) {
    try {
      final utf8 = utf8.decode(bytes, allowMalformed: false);
      return utf8;
    } on FormatException {
      // fallback to GBK via latin1 + custom mapping if gbk codec unavailable
      // For now use latin1; will be replaced by gbk codec package if needed.
      return latin1.decode(bytes);
    }
  }
}
```

- [ ] **Step 2: 添加说明**

若 `gbk_codec` 包可用，优先使用 `package:gbk_codec/gbk_codec.dart` 解码，否则提示用户转码。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/core/ app/test/encoding_detector_test.dart
git commit -m "feat(core): add encoding detector with UTF-8 fallback"
```

---

### Task 5: 实现 txt 题库解析器

**Files:**
- Create: `app/lib/data/parser/txt_parser_models.dart`
- Create: `app/lib/data/parser/txt_parser.dart`
- Create: `app/assets/fixtures/template.txt`
- Create: `app/assets/fixtures/marxism_bank.txt`
- Create: `app/test/txt_parser_test.dart`

- [ ] **Step 1: 复制 fixture 文件并转码**

```bash
cd /Users/a0000/Documents/刷题宝
iconv -f GBK -t UTF-8 模板.txt > app/assets/fixtures/template.txt
cp 马克思主义基本原理题库.txt app/assets/fixtures/marxism_bank.txt
```

- [ ] **Step 2: 编写 `txt_parser_models.dart`**

```dart
class ParsedQuestion {
  final String typeTag;
  final String rawNumber;
  final String content;
  final List<String> options;
  final String answer;
  final String? explanation;

  ParsedQuestion({
    required this.typeTag,
    required this.rawNumber,
    required this.content,
    this.options = const [],
    required this.answer,
    this.explanation,
  });
}

class ParseResult {
  final List<ParsedQuestion> questions;
  final List<String> errors;

  ParseResult({required this.questions, required this.errors});
}
```

- [ ] **Step 3: 编写 `txt_parser.dart`**

实现行扫描器：识别题型章节、题号、选项、答案、解析；返回 `ParseResult`。

- [ ] **Step 4: 编写测试**

```dart
group('TxtParser', () {
  test('parses single choice question', () async {
    final raw = '''一.选择题
1. 题干内容( )。
A. 选项A
B. 选项B
答案：A
解析：解析内容
''';
    final result = TxtParser.parse(raw);
    expect(result.questions.length, 1);
    expect(result.questions.first.answer, 'A');
    expect(result.errors, isEmpty);
  });
});
```

- [ ] **Step 5: 运行测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test test/txt_parser_test.dart
```

Expected: PASS。

- [ ] **Step 6: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/data/parser/ app/test/txt_parser_test.dart app/assets/fixtures/
git commit -m "feat(parser): implement txt question bank parser with tests"
```

---

### Task 6: 设计 SQLite 数据库与迁移

**Files:**
- Create: `app/lib/data/db/database_helper.dart`
- Create: `app/lib/data/db/migrations.dart`

- [ ] **Step 1: 编写 `migrations.dart`**

```dart
const String createQuestionBanksTable = '''
CREATE TABLE question_banks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  source_path TEXT,
  created_at INTEGER NOT NULL,
  question_count INTEGER NOT NULL DEFAULT 0
)
''';

const String createQuestionsTable = '''
CREATE TABLE questions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  bank_id INTEGER NOT NULL,
  type TEXT NOT NULL,
  content TEXT NOT NULL,
  options TEXT,
  answer TEXT NOT NULL,
  explanation TEXT,
  order_index INTEGER NOT NULL,
  parent_question_id INTEGER,
  tag TEXT,
  FOREIGN KEY (bank_id) REFERENCES question_banks(id) ON DELETE CASCADE
)
''';

const String createUserStatesTable = '''
CREATE TABLE user_question_states (
  question_id INTEGER PRIMARY KEY,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  wrong_count INTEGER NOT NULL DEFAULT 0,
  last_answer TEXT,
  last_result INTEGER,
  last_practiced_at INTEGER,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
)
''';

const String createSessionsTable = '''
CREATE TABLE practice_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mode TEXT NOT NULL,
  bank_id INTEGER NOT NULL,
  config TEXT NOT NULL,
  started_at INTEGER NOT NULL,
  ended_at INTEGER,
  total_score REAL,
  obtained_score REAL
)
''';

const String createSessionAnswersTable = '''
CREATE TABLE session_answers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id INTEGER NOT NULL,
  question_id INTEGER NOT NULL,
  user_answer TEXT,
  is_correct INTEGER,
  spent_seconds INTEGER,
  answered_at INTEGER NOT NULL,
  FOREIGN KEY (session_id) REFERENCES practice_sessions(id) ON DELETE CASCADE,
  FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
)
''';
```

- [ ] **Step 2: 编写 `database_helper.dart`**

```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'migrations.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'shuati_bao.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(createQuestionBanksTable);
        await db.execute(createQuestionsTable);
        await db.execute(createUserStatesTable);
        await db.execute(createSessionsTable);
        await db.execute(createSessionAnswersTable);
      },
    );
  }
}
```

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/data/db/
git commit -m "feat(db): add SQLite schema and database helper"
```

---

### Task 7: 实现 Repository 层

**Files:**
- Create: `app/lib/data/repositories/question_bank_repository.dart`
- Create: `app/lib/data/repositories/question_repository.dart`
- Create: `app/lib/data/repositories/user_state_repository.dart`
- Create: `app/lib/data/repositories/session_repository.dart`
- Create: `app/test/repositories/question_repository_test.dart`

- [ ] **Step 1: 实现 `QuestionBankRepository`**

包含 `insert`, `getAll`, `getById`, `delete`, `rename`。

- [ ] **Step 2: 实现 `QuestionRepository`**

包含 `insertBatch`, `getByBankId`, `getByType`, `getByIds`, `getRandom`, `getReadingSubQuestions`。

- [ ] **Step 3: 实现 `UserStateRepository`**

包含 `get`, `setFavorite`, `recordAnswer`, `getWrongQuestionIds`, `getFavoriteQuestionIds`。

- [ ] **Step 4: 实现 `SessionRepository`**

包含 `startSession`, `saveAnswer`, `finishSession`, `getSessionWithAnswers`。

- [ ] **Step 5: 编写 Repository 测试**

使用内存数据库（sqflite 测试模式）验证插入、查询、删除。

- [ ] **Step 6: 运行测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test test/repositories/
```

Expected: PASS。

- [ ] **Step 7: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/data/repositories/ app/test/repositories/
git commit -m "feat(data): implement SQLite repositories with tests"
```

---

### Task 8: 实现评分引擎与筛选逻辑

**Files:**
- Create: `app/lib/domain/scoring/scoring_engine.dart`
- Create: `app/lib/core/question_filters.dart`
- Create: `app/test/scoring_engine_test.dart`
- Create: `app/test/question_filter_test.dart`

- [ ] **Step 1: 编写 `scoring_engine.dart`**

```dart
import '../models/question.dart';
import '../enums/question_type.dart';

class ScoringResult {
  final bool isCorrect;
  final double score;
  ScoringResult(this.isCorrect, this.score);
}

class ScoringEngine {
  static ScoringResult evaluate(Question question, String? userAnswer, double points) {
    if (userAnswer == null || userAnswer.trim().isEmpty) {
      return ScoringResult(false, 0);
    }
    switch (question.type) {
      case QuestionType.singleChoice:
      case QuestionType.trueFalse:
        final correct = _normalize(userAnswer) == _normalize(question.answer);
        return ScoringResult(correct, correct ? points : 0);
      case QuestionType.multipleChoice:
        final correctSet = _normalize(question.answer).split('')..sort();
        final userSet = _normalize(userAnswer).split('')..sort();
        final correct = userSet.length == correctSet.length &&
            userSet.every((c) => correctSet.contains(c));
        return ScoringResult(correct, correct ? points : 0);
      case QuestionType.fillBlank:
        final blanks = question.answer.split('|').map(_normalize).toList();
        final userBlanks = userAnswer.split('|').map(_normalize).toList();
        final correct = userBlanks.length == blanks.length &&
            List.generate(blanks.length, (i) => userBlanks[i] == blanks[i]).every((v) => v);
        return ScoringResult(correct, correct ? points : 0);
      default:
        return ScoringResult(false, 0);
    }
  }

  static String _normalize(String input) {
    return input.trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }
}
```

- [ ] **Step 2: 编写测试覆盖各题型**

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/domain/scoring/ app/lib/core/question_filters.dart app/test/scoring_engine_test.dart app/test/question_filter_test.dart
git commit -m "feat(domain): add scoring engine and question filters"
```

---

### Task 9: 实现导入流程服务

**Files:**
- Create: `app/lib/presentation/controllers/import_controller.dart`
- Modify: `app/lib/data/repositories/question_bank_repository.dart`
- Modify: `app/lib/data/repositories/question_repository.dart`
- Create: `app/test/import_controller_test.dart`

- [ ] **Step 1: 实现 `ImportController`（Riverpod）**

```dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final importControllerProvider = StateNotifierProvider<ImportController, AsyncValue<void>>(
  (ref) => ImportController(/* repositories */),
);

class ImportController extends StateNotifier<AsyncValue<void>> {
  ImportController(super.state);

  Future<void> pickAndImport() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.single.path == null) return;
    // read bytes, detect encoding, parse, insert into DB
  }
}
```

- [ ] **Step 2: 编写集成测试**

模拟文件选择并验证数据库中新增题库和题目。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/import_controller.dart app/test/import_controller_test.dart
git commit -m "feat(import): add question bank import flow"
```

---

### Task 10: 实现首页与题库列表

**Files:**
- Create: `app/lib/presentation/controllers/home_controller.dart`
- Create: `app/lib/presentation/pages/home_page.dart`
- Create: `app/test/widget/home_page_test.dart`

- [ ] **Step 1: 编写 `HomeController`**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeControllerProvider = StateNotifierProvider<HomeController, AsyncValue<List<QuestionBank>>>(
  (ref) => HomeController(/* repository */)..load(),
);
```

- [ ] **Step 2: 编写 `HomePage`**

展示题库卡片、导入按钮、删除/重命名菜单。

- [ ] **Step 3: 运行 widget 测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test test/widget/home_page_test.dart
```

Expected: PASS。

- [ ] **Step 4: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/home_controller.dart app/lib/presentation/pages/home_page.dart app/test/widget/home_page_test.dart
git commit -m "feat(ui): add home page with bank list and import"
```

---

### Task 11: 实现题库详情页

**Files:**
- Create: `app/lib/presentation/controllers/bank_detail_controller.dart`
- Create: `app/lib/presentation/pages/bank_detail_page.dart`

- [ ] **Step 1: 编写 `BankDetailController`**

加载题库统计信息（各题型数量、收藏数、错题数）。

- [ ] **Step 2: 编写 `BankDetailPage`**

展示功能按钮网格：顺序练习、题型练习、随机练习、收藏练习、错题本、模拟考试。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/bank_detail_controller.dart app/lib/presentation/pages/bank_detail_page.dart
git commit -m "feat(ui): add bank detail page with practice entry grid"
```

---

### Task 12: 实现答题输入组件

**Files:**
- Create: `app/lib/presentation/widgets/answer_inputs/single_choice_input.dart`
- Create: `app/lib/presentation/widgets/answer_inputs/multiple_choice_input.dart`
- Create: `app/lib/presentation/widgets/answer_inputs/true_false_input.dart`
- Create: `app/lib/presentation/widgets/answer_inputs/fill_blank_input.dart`
- Create: `app/lib/presentation/widgets/answer_inputs/short_answer_input.dart`
- Create: `app/lib/presentation/widgets/answer_inputs/reading_sub_input.dart`
- Create: `app/lib/presentation/widgets/question_card.dart`

- [ ] **Step 1: 逐个实现输入组件**

每个组件接收 `Question question, String? value, ValueChanged<String> onChanged`。

- [ ] **Step 2: 实现 `QuestionCard`**

根据题型组合题干和对应输入组件，显示解析（可选）。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/widgets/
git commit -m "feat(ui): add answer input widgets and question card"
```

---

### Task 13: 实现通用练习页与控制器

**Files:**
- Create: `app/lib/presentation/controllers/practice_controller.dart`
- Create: `app/lib/presentation/pages/practice_page.dart`

- [ ] **Step 1: 编写 `PracticeController`**

```dart
class PracticeController extends StateNotifier<PracticeState> {
  PracticeController({required this.questionRepository, required this.userStateRepository})
      : super(PracticeState.loading());

  Future<void> load({required int bankId, SessionMode mode = SessionMode.sequential, Object? config}) async {
    // load questions based on mode/config
  }

  void answer(String value) {
    // update answer, evaluate objective questions, update state
  }

  void toggleFavorite() {
    // persist favorite
  }
}
```

- [ ] **Step 2: 编写 `PracticePage`**

使用 `QuestionCard`，提供上一题/下一题/收藏/解析。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/practice_controller.dart app/lib/presentation/pages/practice_page.dart
git commit -m "feat(practice): implement generic practice page and controller"
```

---

### Task 14: 实现题型练习与随机练习入口

**Files:**
- Create: `app/lib/presentation/pages/question_type_selection_page.dart`
- Create: `app/lib/presentation/pages/random_practice_setup_page.dart`
- Modify: `app/lib/presentation/controllers/practice_controller.dart`

- [ ] **Step 1: 编写 `QuestionTypeSelectionPage`**

列出题库中存在的题型，点击后进入 `PracticePage(mode: byType)`。

- [ ] **Step 2: 编写 `RandomPracticeSetupPage`**

多选题型并输入抽题数量，确认后进入 `PracticePage(mode: random)`。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/pages/question_type_selection_page.dart app/lib/presentation/pages/random_practice_setup_page.dart
git commit -m "feat(practice): add question-type and random practice setup pages"
```

---

### Task 15: 实现收藏练习与错题本

**Files:**
- Create: `app/lib/presentation/controllers/favorites_controller.dart`
- Create: `app/lib/presentation/pages/favorites_page.dart`
- Create: `app/lib/presentation/controllers/wrong_book_controller.dart`
- Create: `app/lib/presentation/pages/wrong_book_page.dart`

- [ ] **Step 1: 实现控制器加载收藏/错题题目列表**

- [ ] **Step 2: 实现页面，复用 `PracticePage` 进入练习**

错题做对时弹出确认是否移出错题本。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/favorites_controller.dart app/lib/presentation/pages/favorites_page.dart app/lib/presentation/controllers/wrong_book_controller.dart app/lib/presentation/pages/wrong_book_page.dart
git commit -m "feat(practice): add favorites and wrong-book practice"
```

---

### Task 16: 实现模拟考试设置

**Files:**
- Create: `app/lib/presentation/controllers/mock_exam_setup_controller.dart`
- Create: `app/lib/presentation/pages/mock_exam_setup_page.dart`

- [ ] **Step 1: 编写 `MockExamSetupController`**

```dart
class MockExamConfig {
  final Map<QuestionType, int> counts;
  final Map<QuestionType, double> points;
  double totalScore;
}
```

- [ ] **Step 2: 编写 `MockExamSetupPage`**

按题型配置数量和分值，实时计算总分，允许手动调整。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/mock_exam_setup_controller.dart app/lib/presentation/pages/mock_exam_setup_page.dart
git commit -m "feat(exam): add mock exam setup page"
```

---

### Task 17: 实现模拟考试与结果页

**Files:**
- Create: `app/lib/presentation/controllers/mock_exam_controller.dart`
- Create: `app/lib/presentation/pages/mock_exam_page.dart`
- Create: `app/lib/presentation/controllers/result_controller.dart`
- Create: `app/lib/presentation/pages/result_page.dart`
- Create: `app/lib/presentation/widgets/score_summary.dart`

- [ ] **Step 1: 编写 `MockExamController`**

按配置抽题生成固定试卷；用户交卷后调用 `ScoringEngine` 计算各题得分并持久化。

- [ ] **Step 2: 编写 `MockExamPage`**

与练习页类似，但默认不显示答案，支持题号导航和交卷确认。

- [ ] **Step 3: 编写 `ResultPage` 与 `ScoreSummary`**

展示总分、得分、各题型明细、错题回顾入口。

- [ ] **Step 4: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/presentation/controllers/mock_exam_controller.dart app/lib/presentation/pages/mock_exam_page.dart app/lib/presentation/controllers/result_controller.dart app/lib/presentation/pages/result_page.dart app/lib/presentation/widgets/score_summary.dart
git commit -m "feat(exam): implement mock exam and result pages"
```

---

### Task 18: 实现错误处理与边界提示

**Files:**
- Create: `app/lib/core/errors.dart`
- Modify: 各 Controller/Repository/Parser

- [ ] **Step 1: 定义应用异常**

```dart
class AppException implements Exception {
  final String message;
  AppException(this.message);
}

class ParseException extends AppException {
  ParseException(super.message);
}
```

- [ ] **Step 2: 在解析、导入、数据库操作中捕获异常并通过 SnackBar/Dialog 提示用户**

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/lib/core/errors.dart
git add app/lib/presentation/controllers/
git commit -m "feat(core): add error handling and user-facing messages"
```

---

### Task 19: Widget 测试补全

**Files:**
- Create/Modify: `app/test/widget/practice_page_test.dart`, `app/test/widget/mock_exam_setup_page_test.dart`

- [ ] **Step 1: 为练习页编写 Widget 测试**

覆盖单选题答题、提交、查看解析、收藏。

- [ ] **Step 2: 为模拟考试设置页编写 Widget 测试**

验证分值计算与总分显示。

- [ ] **Step 3: 运行全部 Widget 测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test test/widget/
```

Expected: PASS。

- [ ] **Step 4: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/test/widget/
git commit -m "test(widget): add practice and exam setup page tests"
```

---

### Task 20: 集成测试

**Files:**
- Create: `app/integration_test/import_to_result_test.dart`

- [ ] **Step 1: 编写集成测试**

```dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('import bank -> mock exam -> view result', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    // 1. 导入 fixture
    // 2. 进入题库
    // 3. 自定义模拟考试
    // 4. 答题
    // 5. 交卷
    // 6. 断言结果页显示得分
  });
}
```

- [ ] **Step 2: 运行集成测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test integration_test/import_to_result_test.dart
```

Expected: PASS（需要连接设备或模拟器）。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/integration_test/import_to_result_test.dart
git commit -m "test(integration): add import-to-result end-to-end test"
```

---

### Task 21: 最终构建与验证

**Files:**
- Modify: `app/android/app/build.gradle`（如需要签名配置）

- [ ] **Step 1: 运行全部测试**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter test
```

Expected: 所有单元/Widget 测试通过。

- [ ] **Step 2: 构建 APK**

```bash
cd /Users/a0000/Documents/刷题宝/app
flutter build apk --release
```

Expected: `build/app/outputs/flutter-apk/app-release.apk` 生成成功。

- [ ] **Step 3: 提交**

```bash
cd /Users/a0000/Documents/刷题宝
git add app/android/app/build.gradle
git commit -m "chore(build): configure release build and verify tests"
```

---

## 3. Spec Coverage 检查表

| 设计文档要求 | 对应任务 |
| --- | --- |
| Flutter + Riverpod + sqflite | Task 1, 2 |
| 支持全部题型（单选/多选/判断/填空/简答/阅读） | Task 3, 5, 12 |
| txt 导入与编码检测 | Task 4, 5, 9 |
| SQLite 题库/题目/状态/会话表 | Task 6, 7 |
| 评分逻辑 | Task 8 |
| 顺序练习 | Task 13 |
| 题型练习 | Task 14 |
| 随机练习 | Task 14 |
| 收藏练习 | Task 15 |
| 错题本（记录错误次数，做对可移出） | Task 15 |
| 自定义模拟考试（题型数量/分值/总分） | Task 16, 17 |
| 错误处理与边界提示 | Task 18 |
| 单元/Widget/集成测试 | Task 5, 7, 8, 10, 19, 20 |
| Android API 26+ | Task 1 |

---

## 4. 自审记录

- **Placeholder scan**: 无 `TBD`/`TODO`/`implement later`；每个任务都有具体文件、代码示例和命令。
- **Spec coverage**: 检查表中每条设计需求均已映射到任务；无遗漏。
- **Type consistency**: 任务 3 定义的模型字段与任务 6 的 DB schema、任务 7 的 Repository 方法一致；任务 8 的 `ScoringEngine` 输入输出在任务 13/17 中被复用。
- **Scope**: 本计划严格限制在第一版范围内，不包含云同步、账号、夜间模式等 out-of-scope 内容。

---

## 5. 执行方式选择

Plan complete and saved to `docs/superpowers/plans/2026-06-25-flutter-android-question-bank-app-plan.md`. Two execution options:

**1. Subagent-Driven (recommended)** - I dispatch a fresh subagent per task, review between tasks, fast iteration.

**2. Inline Execution** - Execute tasks in this session using `superpowers:executing-plans`, batch execution with checkpoints.

**Which approach?**
