class ExpressionBuffer {
  final StringBuffer _buf = StringBuffer();

  int _openParens = 0;

  String get text => _buf.toString();
  bool get isEmpty => _buf.isEmpty;

  // ========= helpers =========

  bool get _endsWithDigit =>
      _buf.isNotEmpty && RegExp(r'\d$').hasMatch(_buf.toString());

  bool get _endsWithOperator =>
      _buf.isNotEmpty && RegExp(r'[+\-×÷^]$').hasMatch(_buf.toString());

  bool get _endsWithOpenParen =>
      _buf.isNotEmpty && _buf.toString().endsWith('(');

  bool get _endsWithCloseParen =>
      _buf.isNotEmpty && _buf.toString().endsWith(')');

  bool get _currentNumberHasDot {
    final m = RegExp(r'(\d+\.?\d*)$').firstMatch(_buf.toString());
    return m != null && m.group(0)!.contains('.');
  }

  // ========= public API =========

  void clear() {
    _buf.clear();
    _openParens = 0;
  }

  // ---- digits ----

  void appendDigit(String d) {
    if (_endsWithCloseParen) return; // e.g. ")2" — запрещено

    _buf.write(d);
  }

  // ---- dot ----

  void appendDot() {
    if (_endsWithCloseParen) return;

    if (!_endsWithDigit) {
      // начинаем число с 0.
      _buf.write('0.');
      return;
    }

    if (_currentNumberHasDot) return;

    _buf.write('.');
  }

  // ---- operators ----

  void appendOperator(String op) {
    if (op == '(') {
      if (_endsWithDigit || _endsWithCloseParen) return; // "2(" запрещено
      _buf.write('(');
      _openParens++;
      return;
    }

    if (_buf.isEmpty) {
      if (op == '-') {
        _buf.write('-'); // унарный минус
      }
      return;
    }

    if (_endsWithOperator || _endsWithOpenParen) {
      // разрешаем только унарный минус
      if (op == '-' && !_endsWithOperator) {
        _buf.write('-');
      }
      return;
    }

    _buf.write(op);
  }

  // ---- close paren ----

  bool get canCloseParen =>
      _openParens > 0 && (_endsWithDigit || _endsWithCloseParen);

  void appendCloseParen() {
    if (!canCloseParen) return;

    _buf.write(')');
    _openParens--;
  }
}
