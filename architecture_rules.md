# Правила архитектуры Flutter проекта

## Обзор архитектуры

Проект следует принципам **Clean Architecture** с использованием паттерна **Elementary** (WidgetModel) для управления состоянием и **Provider** для dependency injection.

## Структура проекта

### Корневая структура
```
lib/
├── main.dart                    # Точка входа приложения
├── runner.dart                  # Инициализация приложения
├── config/                      # Конфигурация приложения
├── core/                        # Ядро приложения
├── features/                    # Функциональные модули
├── uikit/                       # UI компоненты
├── l10n/                        # Локализация
├── util/                        # Утилиты
├── api/                         # API слой
├── common/                      # Общие компоненты
└── persistence/                 # Хранение данных
```

### Структура фичи (Feature)
```
features/{feature_name}/
├── data/                        # Слой данных
│   ├── repositories/            # Реализации репозиториев
│   └── converters/              # Конвертеры данных
├── domain/                      # Доменный слой
│   ├── entities/                # Доменные сущности
│   ├── repositories/            # Интерфейсы репозиториев
│   └── services/                # Доменные сервисы
├── presentation/                # Слой представления
│   ├── {feature_name}_flow.dart # Flow для фичи
│   ├── screens/                 # Экраны
│   │   └── {screen_name}/
│   │       ├── {screen_name}_screen.dart
│   │       ├── {screen_name}_wm.dart
│   │       └── {screen_name}_model.dart
│   └── widgets/                 # Виджеты фичи
└── di/                          # Dependency Injection
    └── {feature_name}_scope.dart
```

## Архитектурные принципы

### 1. Clean Architecture
- **Domain** - бизнес-логика, не зависит от внешних слоев
- **Data** - реализация репозиториев, работа с внешними источниками
- **Presentation** - UI слой, зависит от Domain

### 2. Elementary Pattern
- **WidgetModel** - управление состоянием и бизнес-логикой
- **Model** - хранение данных и состояния
- **Screen** - UI компонент
- **Flow** - навигационный контейнер для группы экранов

### 3. Dependency Injection
- Использование **Provider** для DI
- **Scope** классы для управления зависимостями фич
- Интерфейсы для всех сервисов и репозиториев

## Обязательные зависимости

### Основные пакеты
```yaml
dependencies:
  # UI и навигация
  auto_route: ^7.8.4
  elementary: ^3.2.1
  
  # State management
  provider: 6.1.2
  
  # Локальное хранение
  shared_preferences: ^2.5.3
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # Утилиты
  intl: 0.20.2
  logger: ^2.6.1
  path: 1.9.1

dev_dependencies:
  # Code generation
  auto_route_generator: ^7.3.2
  build_runner: ^2.4.7
  hive_generator: ^2.0.1
  freezed: ^2.4.6
  json_serializable: ^6.7.1
  theme_tailor: ^2.1.0
```

## Правила именования

### Файлы и директории
- **Файлы**: `snake_case`
- **Директории**: `snake_case`
- **Фичи**: `snake_case`

### Классы и интерфейсы
- **Классы**: `PascalCase`
- **Интерфейсы**: `IPascalCase` (префикс I)
- **Enums**: `PascalCase`
- **Extensions**: `PascalCase`

### Методы и переменные
- **Методы**: `camelCase`
- **Переменные**: `camelCase`
- **Константы**: `UPPER_SNAKE_CASE`
- **Приватные поля**: `_camelCase`

## Структура файлов

### WidgetModel
```dart
/// {@template {feature_name}_wm.class}
/// WidgetModel для {FeatureName}.
/// {@endtemplate}
class {FeatureName}WM extends BaseWidgetModel<{FeatureName}Screen, {FeatureName}Model> 
    implements I{FeatureName}WM {
  
  /// {@macro {feature_name}_wm.class}
  {FeatureName}WM(super._model, {required SnackQueueController snackController})
      : super(snackController: snackController);
}
```

### Model
```dart
/// {@template {feature_name}_model.class}
/// Model для {FeatureName}.
/// {@endtemplate}
class {FeatureName}Model extends ElementaryModel {
  /// {@macro {feature_name}_model.class}
  {FeatureName}Model({required I{FeatureName}Repository repository})
      : _repository = repository;

  final I{FeatureName}Repository _repository;
}
```

### Screen
```dart
/// {@template {feature_name}_screen.class}
/// {FeatureName}Screen - экран {feature_name}.
/// {@endtemplate}
class {FeatureName}Screen extends ElementaryWidget<I{FeatureName}WM> {
  /// {@macro {feature_name}_screen.class}
  const {FeatureName}Screen({super.key});

  @override
  Widget build(I{FeatureName}WM wm) {
    return Scaffold(
      // UI implementation
    );
  }
}
```

### Scope
```dart
/// {@template {feature_name}_scope.class}
/// Интерфейс области видимости {feature_name}.
/// {@endtemplate}
abstract interface class I{FeatureName}Scope implements IDisposableObject {
  /// Репозиторий {feature_name}.
  I{FeatureName}Repository get {featureName}Repository;
}

/// {@template {feature_name}_scope.class}
/// Реализация области видимости {feature_name}.
/// {@endtemplate}
final class {FeatureName}Scope extends DisposableObject implements I{FeatureName}Scope {
  @override
  late final I{FeatureName}Repository {featureName}Repository;

  /// Фабричный конструктор для [I{FeatureName}Scope].
  factory {FeatureName}Scope.create(BuildContext context) {
    final appScope = context.read<IAppScope>();
    
    final {featureName}Repository = {FeatureName}Repository(
      logWriter: appScope.logger,
    );

    return {FeatureName}Scope({featureName}Repository);
  }

  /// {@macro {feature_name}_scope.class}
  {FeatureName}Scope(this.{featureName}Repository);
}
```

## Конфигурация проекта

### pubspec.yaml
```yaml
name: {project_name}
description: "{Project description}"
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.8.0
  flutter: 3.32.0

flutter:
  generate: true
  uses-material-design: true
```

### analysis_options.yaml
```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    public_member_api_docs: true

analyzer:
  exclude:
    - lib/**/*.g.dart
    - lib/assets/**
    - tools/bricks/**/__brick__/**

dart_code_metrics:
  extends:
    - analysis/all.yaml
  rules:
    - prefer-correct-callback-field-name:
        name-pattern: "(^on[A-Z]+)|(^[a-zA-z]+Factory$)|(^[a-zA-z]+Builder$)"
```

### build.yaml
```yaml
targets:
  $default:
    builders:
      json_serializable:
        options:
          include_if_null: true
      flutter_gen_runner:
        options:
          output: lib/gen/
          line_length: 120
```

## UI Kit структура

### Организация UI компонентов
```
uikit/
├── alerts/                      # Диалоги и алерты
├── buttons/                     # Кнопки
├── colors/                      # Цветовые схемы
├── dialogs/                     # Диалоги
├── fields/                      # Поля ввода
├── layout_helpers/              # Помощники макета
├── others/                      # Прочие компоненты
├── progress/                    # Индикаторы прогресса
├── scaffold/                    # Scaffold компоненты
├── sizes/                       # Размеры
├── text/                        # Текстовые стили
└── themes/                      # Темы
```

### Цветовая схема
```dart
@immutable
@TailorMixin(themeGetter: ThemeGetter.onBuildContext)
class AppColorScheme extends ThemeExtension<AppColorScheme>
    with _$AppColorSchemeTailorMixin {
  // Цвета приложения
}
```

## Локализация

### Структура
```
l10n/
├── app_en.arb                   # Английские строки
├── app_ru.arb                   # Русские строки
├── app_localizations.dart       # Основной класс
├── app_localizations_en.dart    # Генерируемый EN
├── app_localizations_ru.dart    # Генерируемый RU
└── app_localizations_x.dart     # Генерируемый X
```

### Использование
```dart
// В WidgetModel
AppLocalizations get l10n => context.l10n;

// В UI
Text(wm.l10n.someString)
```

## Навигация

### AutoRoute конфигурация
```dart
@AutoRouterConfig(replaceInRouteName: 'Flow|Screen|Widget,Route')
abstract class AppRouter extends _$AppRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();
}
```

### Flow структура
```dart
/// {@template {feature_name}_flow.class}
/// Flow для {FeatureName}.
/// {@endtemplate}
class {FeatureName}Flow extends StatelessWidget {
  /// {@macro {feature_name}_flow.class}
  const {FeatureName}Flow({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ICalculatorScope>(
          create: (_) => CalculatorScope.create(context),
        ),
      ],
      child: const AutoRouter(),
    );
  }
}
```

## Генерация кода

### Mason Bricks
```yaml
# mason.yaml
bricks:
  feature:
    path: ./tools/bricks/feature
```

### Использование
```bash
mason make feature --name calculator
```

## Тестирование

### Структура тестов
```
test/
├── {feature_name}_test.dart     # Unit тесты
├── {feature_name}_wm_test.dart  # WidgetModel тесты
└── widget_test.dart             # Widget тесты
```

### Пример теста
```dart
void main() {
  group('{FeatureName}WM', () {
    late {FeatureName}WM wm;
    late Mock{FeatureName}Repository mockRepository;

    setUp(() {
      mockRepository = Mock{FeatureName}Repository();
      wm = {FeatureName}WM(
        {FeatureName}Model(repository: mockRepository),
        snackController: MockSnackQueueController(),
      );
    });

    test('should initialize correctly', () {
      expect(wm, isNotNull);
    });
  });
}
```

## Логирование

### Использование Logger
```dart
class SomeService {
  SomeService({required ILogWriter logWriter}) : _logWriter = logWriter;
  
  final ILogWriter _logWriter;
  
  void someMethod() {
    _logWriter.info('Some info message');
    _logWriter.error('Error message', error: error);
  }
}
```

## Обработка ошибок

### Базовые типы ошибок
```dart
// В core/failures/
abstract class Failure {}
class NoInternetFailure extends Failure {}
class TimeoutFailure extends Failure {}
class ServerInternalFailure extends Failure {}
class ApiFailure extends Failure {}
```

### Обработка в WidgetModel
```dart
@override
void onErrorHandle(Object error) {
  switch (error) {
    case NoInternetFailure():
      _showSnack(message: l10n.noInternet);
    case TimeoutFailure():
      _showSnack(message: l10n.timeout);
    // ...
  }
  super.onErrorHandle(error);
}
```

## Правила кодирования

### Импорты
1. Dart/Flutter импорты
2. Сторонние пакеты
3. Локальные импорты (относительные к lib/)

### Документация
- Используйте `/// {@template name.class}` для классов
- Используйте `/// {@macro name.class}` для ссылок на шаблоны
- Документируйте публичные методы и свойства

### Комментарии
- Все комментарии на русском языке
- TODO комментарии на русском
- Технические термины можно оставлять на английском

## Примеры использования

### Создание новой фичи
1. Создать структуру директорий
2. Сгенерировать код через Mason: `mason make feature --name {feature_name}`
3. Реализовать интерфейсы репозиториев
4. Создать реализации репозиториев
5. Реализовать WidgetModel и Model
6. Создать UI компоненты
7. Настроить Scope и DI
8. Добавить маршруты в AppRouter

### Добавление нового экрана
1. Создать папку экрана в `presentation/screens/`
2. Создать `{screen_name}_screen.dart`, `{screen_name}_wm.dart`, `{screen_name}_model.dart`
3. Добавить маршрут в AppRouter
4. Создать тесты

Этот файл правил обеспечивает единообразие архитектуры и структуры проекта, облегчая разработку и поддержку кода.
