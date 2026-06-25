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
  obtained_score REAL,
  FOREIGN KEY (bank_id) REFERENCES question_banks(id) ON DELETE CASCADE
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
