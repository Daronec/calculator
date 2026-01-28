/// {@template paperless_tape_service.class}
/// Сервис для хранения истории операций калькулятора (Paperless Tape).
/// Хранит последние N операций в формате ленты, как в оригинальном калькуляторе Pipe Trades Pro.
/// {@endtemplate}
abstract interface class IPaperlessTapeService {
  /// Добавить запись в ленту.
  /// Запись добавляется в начало списка (самая новая первая).
  void addEntry(String entry);

  /// Получить все записи ленты.
  /// Возвращает список записей, отсортированных от новых к старым.
  List<String> getEntries();

  /// Очистить ленту.
  void clear();

  /// Получить количество записей в ленте.
  int get entryCount;

  /// Получить максимальный размер ленты.
  int get maxSize;

  /// Проверить, пуста ли лента.
  bool get isEmpty;

  /// Проверить, заполнена ли лента до максимума.
  bool get isFull;
}

/// {@macro paperless_tape_service.class}
final class PaperlessTapeService implements IPaperlessTapeService {
  // Статический синглтон для глобального доступа
  static PaperlessTapeService? _instance;
  
  /// Получить глобальный экземпляр сервиса
  static PaperlessTapeService get instance {
    _instance ??= PaperlessTapeService._internal();
    return _instance!;
  }
  
  final int _maxSize;
  final List<String> _tape = [];

  /// Внутренний конструктор для синглтона
  PaperlessTapeService._internal({int maxSize = 30}) : _maxSize = maxSize {
    print('PaperlessTapeService: создан новый экземпляр синглтона (hashCode: ${hashCode})');
  }

  /// {@macro paperless_tape_service.class}
  /// Используйте [instance] для получения глобального экземпляра
  factory PaperlessTapeService({int maxSize = 30}) {
    // Всегда возвращаем один и тот же экземпляр
    if (_instance == null) {
      _instance = PaperlessTapeService._internal(maxSize: maxSize);
    } else {
      print('PaperlessTapeService: возвращаем существующий экземпляр (hashCode: ${_instance.hashCode})');
    }
    return instance;
  }

  @override
  void addEntry(String entry) {
    if (entry.isEmpty) {
      print('PaperlessTapeService: попытка добавить пустую запись, игнорируем');
      return;
    }

    print('PaperlessTapeService: добавляем запись: "$entry"');
    print('PaperlessTapeService: текущее количество записей до добавления: ${_tape.length}');

    // Добавляем в начало списка (самая новая первая)
    _tape.insert(0, entry);

    // Если превышен максимальный размер, удаляем самую старую запись
    if (_tape.length > _maxSize) {
      _tape.removeLast();
    }

    print('PaperlessTapeService: количество записей после добавления: ${_tape.length}');
  }

  @override
  List<String> getEntries() {
    print('PaperlessTapeService: getEntries вызван, количество записей: ${_tape.length}');
    // Возвращаем неизменяемый список
    return List.unmodifiable(_tape);
  }

  @override
  void clear() {
    _tape.clear();
  }

  @override
  int get entryCount => _tape.length;

  @override
  int get maxSize => _maxSize;

  @override
  bool get isEmpty => _tape.isEmpty;

  @override
  bool get isFull => _tape.length >= _maxSize;
}
