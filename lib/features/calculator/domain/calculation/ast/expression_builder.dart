import 'package:calc/features/calculator/domain/calculation/ast/expr_node.dart';
import 'package:calc/features/calculator/domain/calculation/ast/expr_token.dart';
import 'package:calc/features/calculator/domain/calculation/core/binary_op.dart';

/// {@template expression_builder.class}
/// Единственное место, где собирается выражение.
///
/// Expression ≠ String.
/// AST хранит только числа и операторы.
/// Дробь → число ДО AST.
/// Unit / Conv → вне AST.
/// calculate() = eval(AST).
/// {@endtemplate}
class ExpressionBuilder {
  final List<ExprToken> _tokens = [];

  /// Добавить число в выражение
  void addNumber(double value) {
    _tokens.add(NumberToken(value));
  }

  /// Добавить оператор в выражение
  /// 
  /// Защита: два оператора подряд игнорируются.
  void addOperator(BinaryOp op) {
    // Защита: два оператора подряд
    if (_tokens.isEmpty || _tokens.last is OperatorToken) {
      return;
    }
    _tokens.add(OperatorToken(op));
  }

  /// Проверить, пусто ли выражение
  bool get isEmpty => _tokens.isEmpty;

  /// Построить AST из токенов
  /// 
  /// Выполняет парсинг с учетом приоритета операций:
  /// 1. * /
  /// 2. + -
  ExprNode build() {
    if (_tokens.isEmpty) {
      return NumberNode(0);
    }

    // Шаг 1: * / (высокий приоритет)
    final high = _reduce(
      _tokens,
      {BinaryOp.mul, BinaryOp.div},
    );

    // Шаг 2: + - (низкий приоритет)
    final low = _reduce(
      high,
      {BinaryOp.add, BinaryOp.sub},
    );

    // Должен остаться один узел
    if (low.length != 1) {
      throw StateError(
        'Ошибка построения AST: ожидался один узел, получено ${low.length}',
      );
    }

    return low.single as ExprNode;
  }

  /// Редуцировать токены с заданными операторами
  /// 
  /// Преобразует токены в узлы AST, применяя операции с заданным приоритетом.
  /// 
  /// Алгоритм: проходим слева направо, находим операторы нужного приоритета,
  /// создаем бинарные узлы, заменяя токены на узлы.
  List<dynamic> _reduce(
    List<dynamic> input,
    Set<BinaryOp> ops,
  ) {
    // Сначала преобразуем все NumberToken в NumberNode
    final nodes = input.map((item) {
      if (item is NumberToken) {
        return NumberNode(item.value) as dynamic;
      }
      return item;
    }).toList();

    // Теперь обрабатываем операторы нужного приоритета
    final out = <dynamic>[];
    int i = 0;

    while (i < nodes.length) {
      final item = nodes[i];

      if (item is OperatorToken && ops.contains(item.op)) {
        // Нашли оператор с нужным приоритетом
        // Берем левый операнд из стека
        if (out.isEmpty) {
          throw StateError('Ошибка парсинга: нет левого операнда для оператора ${item.op}');
        }
        final left = out.removeLast() as ExprNode;

        // Берем правый операнд из следующего элемента
        i++;
        if (i >= nodes.length) {
          throw StateError('Ошибка парсинга: нет правого операнда для оператора ${item.op}');
        }
        final rightItem = nodes[i];
        ExprNode right;
        if (rightItem is NumberNode) {
          right = rightItem;
        } else if (rightItem is NumberToken) {
          right = NumberNode(rightItem.value);
        } else {
          throw StateError(
            'Ошибка парсинга: ожидался NumberNode или NumberToken, получен ${rightItem.runtimeType}',
          );
        }

        // Создаем бинарный узел
        out.add(
          BinaryNode(
            left,
            right,
            item.op,
          ),
        );
      } else {
        // Не оператор с нужным приоритетом - добавляем как есть
        out.add(item);
      }
      i++;
    }
    return out;
  }

  /// Очистить выражение
  void clear() {
    _tokens.clear();
  }

  @override
  String toString() {
    return _tokens.map((t) => t.toString()).join(' ');
  }
}
