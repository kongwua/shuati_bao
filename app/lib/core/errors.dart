class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => 'AppException: $message';
}

class ParseException extends AppException {
  final int? lineNumber;

  const ParseException(super.message, {this.lineNumber});

  @override
  String toString() {
    final prefix = lineNumber == null ? '' : '第 $lineNumber 行: ';
    return 'ParseException: $prefix$message';
  }
}
