import 'dart:async';

import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/notebook/di/notebook_scope.dart';
import 'package:calc/features/notebook/domain/entities/note.dart';
import 'package:calc/features/notebook/domain/entities/note_input_source.dart';
import 'package:calc/features/notebook/domain/entities/note_status.dart';
import 'package:calc/features/notebook/domain/entities/note_type.dart';
import 'package:calc/features/notebook/domain/services/note_export_service.dart';
import 'package:calc/features/notebook/domain/services/no_speech_service.dart';
import 'package:calc/core/utils/history_stack.dart';
import 'package:calc/core/utils/cursor_anchor.dart';
import 'package:calc/features/notebook/domain/entities/draft_state.dart';
import 'package:calc/features/notebook/domain/utils/note_title_generator.dart';
import 'package:calc/features/notebook/presentation/models/note_editor_state.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/editor_view_mode.dart';
import 'package:calc/features/notebook/presentation/screens/note_editor/note_editor_model.dart';
import 'package:calc/persistence/storage/field_mode_storage.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [NoteEditorWM].
NoteEditorWM defaultNoteEditorWMFactory(BuildContext context) {
  final scope = context.read<INotebookScope>();
  final snackController = SnackQueueProvider.of(context);

  return NoteEditorWM(
    NoteEditorModel(repository: scope.repository),
    snackController: snackController,
    speechService: scope.speechService,
    exportService: scope.noteExportService,
  );
}

/// Interface for [NoteEditorWM].
abstract interface class INoteEditorWM implements IBaseWidgetModel {
  /// Состояние редактора
  NoteEditorState get state;

  /// Заголовок заметки (для обратной совместимости)
  ValueNotifier<String> get title;

  /// Содержимое заметки (для обратной совместимости)
  ValueNotifier<String> get content;


  // Voice input intentionally removed.

  /// Заметка для редактирования (null для новой заметки)
  Note? get note;

  /// Установить заметку для редактирования
  void setNote(Note? note);

  /// Контроллер для поля заголовка
  TextEditingController get titleController;

  /// Контроллер для поля содержимого
  TextEditingController get contentController;

  /// FocusNode для поля заголовка
  FocusNode get titleFocusNode;

  /// FocusNode для поля содержимого
  FocusNode get contentFocusNode;

  /// ScrollController для автоскролла при вставке текста
  ScrollController get contentScrollController;

  /// GlobalKey для доступа к RenderObject TextField (для Scrollable.ensureVisible)
  /// 
  /// Устанавливается из виджета NoteEditor для sticky-cursor функциональности.
  GlobalKey? get textFieldKey;
  set textFieldKey(GlobalKey? key);

  /// Восстановить видимость курсора (sticky-cursor)
  /// 
  /// Использует Scrollable.ensureVisible через GlobalKey.
  /// Не работает, если пользователь сам скроллит.
  void ensureCursorVisible();

  /// Обновить заголовок
  void updateTitle(String title);

  /// Обновить содержимое
  void updateContent(String content);

  /// Сохранить заметку
  Future<void> saveNote();

  /// Callback для обновления списка заметок после сохранения
  VoidCallback? get onNoteSaved;

  /// Установить callback для обновления списка заметок
  void setOnNoteSaved(VoidCallback? callback);

  /// Форматирует дату и время
  String formatDateTime(DateTime dateTime);

  /// Возврат назад
  void goBack();

  /// Закрыть диалог
  void closeDialog();

  /// Попытка закрыть редактор с проверкой несохранённых изменений
  Future<bool> onTryClose();

  /// Загрузить заметку по ID
  Future<void> loadNoteById(String noteId);

  /// Проверить, можно ли редактировать заметку
  bool get canEdit;

  /// Проверить, можно ли сохранить заметку
  bool get canSave;

  /// Установить параметры редактора
  void setEditorParams({
    NoteType? type,
    NoteInputSource? source,
    String? contextKey,
  });

  /// Установить режим принудительного редактирования
  void setForceEdit(bool force);

  /// Черновик заметки
  DraftState get draft;

  /// Проверить, есть ли несохранённые изменения
  bool get hasUnsavedChanges;

  /// Отменить последнее изменение
  void undo();

  /// Повторить отменённое изменение
  void redo();

  /// Включён ли Field Mode (полевой режим)
  bool get isFieldMode;

  /// Переключить Field Mode
  Future<void> toggleFieldMode();

  /// Можно ли отменить
  bool get canUndo;

  /// Можно ли повторить
  bool get canRedo;

  // Voice input intentionally removed.


  /// Экспортировать заметку в Markdown
  Future<void> exportMarkdown();

  /// Экспортировать заметку в PDF
  Future<void> exportPdf();
}

/// {@template note_editor_wm.class}
/// [WidgetModel] for [NoteEditorScreen].
/// {@endtemplate}
final class NoteEditorWM extends BaseWidgetModel<ElementaryWidget<INoteEditorWM>, NoteEditorModel> 
    with WidgetsBindingObserver
    implements INoteEditorWM {
  /// Состояние редактора
  NoteEditorState _state = NoteEditorState.initial();

  /// Черновик заметки
  DraftState _draft = DraftState.empty();

  /// История для undo/redo (ограничена 100 элементами)
  final HistoryStack<DraftState> _history = HistoryStack<DraftState>(maxSize: 100);
  
  /// Флаг для предотвращения фиксации состояния при undo/redo
  bool _isUndoRedoInProgress = false;


  /// Таймер для autosave
  Timer? _autosaveTimer;

  /// Сервис распознавания речи (заглушка - голосовой ввод отключен)
  final NoSpeechService _speechService;

  /// Сервис экспорта заметок
  final NoteExportService _exportService;

  /// Хранилище для Field Mode
  final FieldModeStorage _fieldModeStorage = FieldModeStorage();

  /// Включён ли Field Mode (полевой режим)
  bool _isFieldMode = false;

  @override
  bool get isFieldMode => _isFieldMode;

  /// Начальная позиция для отслеживания свайпа вниз при long press
  // Voice input intentionally removed.

  /// ValueNotifier для обратной совместимости
  @override
  late final ValueNotifier<String> title = ValueNotifier<String>('');

  @override
  late final ValueNotifier<String> content = ValueNotifier<String>('');

  /// Режим отображения редактора
  EditorViewMode _viewMode = EditorViewMode.edit;

  /// Режим отображения редактора
  EditorViewMode get viewMode => _viewMode;

  // Voice input intentionally removed.
  // Поле оставлено для совместимости, но не является частью интерфейса
  late final ValueNotifier<bool> isRecording = ValueNotifier<bool>(false);

  /// Контроллер для поля заголовка
  @override
  late final TextEditingController titleController;

  /// Контроллер для поля содержимого
  @override
  late final TextEditingController contentController;

  /// FocusNode для поля заголовка
  @override
  late final FocusNode titleFocusNode;

  /// FocusNode для поля содержимого
  @override
  late final FocusNode contentFocusNode;

  /// ScrollController для автоскролла при вставке текста
  @override
  final ScrollController contentScrollController = ScrollController();

  /// Якорь позиции курсора для sticky-cursor функциональности
  final CursorAnchor cursorAnchor = CursorAnchor();

  /// Флаг, указывающий, что пользователь сам скроллит (временно отключаем автопривязку)
  bool _userScrolled = false;

  /// Таймер для сброса флага ручного скролла
  Timer? _userScrollResetTimer;

  /// GlobalKey для доступа к RenderObject TextField (для Scrollable.ensureVisible)
  GlobalKey? _textFieldKey;

  @override
  GlobalKey? get textFieldKey => _textFieldKey;

  @override
  set textFieldKey(GlobalKey? key) {
    _textFieldKey = key;
  }

  Note? _note;
  VoidCallback? _onNoteSaved;
  bool _forceEdit = false;

  @override
  NoteEditorState get state => _state;

  @override
  DraftState get draft => _draft;

  @override
  bool get hasUnsavedChanges {
    if (_note == null) {
      return !_draft.isEmpty;
    }
    return !_draft.equals(_note!);
  }

  @override
  bool get canUndo => _history.canUndo;

  @override
  bool get canRedo => _history.canRedo;

  @override
  Note? get note => _note;

  @override
  VoidCallback? get onNoteSaved => _onNoteSaved;

  @override
  void setOnNoteSaved(VoidCallback? callback) {
    _onNoteSaved = callback;
  }

  /// Установить режим принудительного редактирования
  /// 
  /// Используется для редактирования decision заметок.
  @override
  void setForceEdit(bool force) {
    _forceEdit = force;
  }

  /// Проверить, можно ли редактировать заметку
  /// 
  /// Decision заметки по умолчанию read-only, требуют forceEdit.
  @override
  bool get canEdit {
    if (_note == null) {
      return true; // Новая заметка всегда редактируема
    }
    if (_note!.type == NoteType.decision && !_forceEdit) {
      return false;
    }
    return true;
  }

  /// Проверить, можно ли сохранить заметку
  @override
  bool get canSave {
    if (!canEdit) {
      return false;
    }
    if (_state.title.trim().isEmpty) {
      return false;
    }
    // Для constraint требуется contextKey
    final noteType = _note?.type ?? model.type ?? NoteType.todo;
    final contextKey = _note?.contextKey ?? model.contextKey;
    return model.canSaveNote(type: noteType, contextKey: contextKey);
  }

  /// {@macro note_editor_wm.class}
  NoteEditorWM(
    super._model, {
    required super.snackController,
    required NoSpeechService speechService,
    required NoteExportService exportService,
  }) : _speechService = speechService,
       _exportService = exportService {
    titleController = TextEditingController();
    contentController = TextEditingController();
    titleFocusNode = FocusNode();
    contentFocusNode = FocusNode();
    
    // Отслеживание ручного скролла пользователя
    contentScrollController.addListener(_onScrollChanged);
    
    // VoiceInputController создаётся лениво только при использовании
    // НЕ инициализируем здесь, чтобы избежать ранней инициализации SpeechToText
    
  }

  /// Обработчик изменения скролла (для отслеживания ручного скролла)
  void _onScrollChanged() {
    if (contentScrollController.position.isScrollingNotifier.value) {
      _userScrolled = true;
      // Сбрасываем таймер, если он был установлен
      _userScrollResetTimer?.cancel();
      // Устанавливаем таймер для сброса флага через 1.5 секунды
      _userScrollResetTimer = Timer(const Duration(milliseconds: 1500), () {
        _userScrolled = false;
      });
    }
  }

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    // Подписываемся на изменения lifecycle для обработки interruptions
    WidgetsBinding.instance.addObserver(this);
    // Загружаем состояние Field Mode
    _loadFieldMode();
    // Инициализируем заметку из параметров диалога
    // Заметка будет установлена через setNote при создании диалога
  }

  /// Загрузить состояние Field Mode из хранилища
  Future<void> _loadFieldMode() async {
    _isFieldMode = await _fieldModeStorage.load();
  }

  /// Переключить Field Mode
  @override
  Future<void> toggleFieldMode() async {
    _isFieldMode = !_isFieldMode;
    await _fieldModeStorage.save(_isFieldMode);
  }

  @override
  void dispose() {
    // Отписываемся от lifecycle
    WidgetsBinding.instance.removeObserver(this);
    
    // Остальная очистка ресурсов
    _autosaveTimer?.cancel();
    title.dispose();
    content.dispose();
    titleController.dispose();
    contentController.dispose();
    titleFocusNode.dispose();
    contentFocusNode.dispose();
    _userScrollResetTimer?.cancel();
    contentScrollController.removeListener(_onScrollChanged);
    contentScrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Voice input intentionally removed - lifecycle handling removed.
  }

  @override
  void setNote(Note? note) {
    _note = note;
    // Очищаем историю при загрузке новой заметки
    _history.clear();
    
    if (note != null) {
      // Инициализируем черновик из заметки, затем загрузим сохранённый черновик
      _draft = DraftState.fromNote(note);
      _updateState(NoteEditorState(
        title: _draft.title,
        content: _draft.content,
      ));
      titleController.text = _draft.title;
      contentController.text = _draft.content;
      
      // Загружаем черновик асинхронно, если он есть
      _loadDraftIfExists(note.id);
    } else {
      // Для новой заметки инициализируем пустой черновик
      _draft = DraftState.empty();
      _updateState(NoteEditorState(
        title: '',
        content: '',
      ));
      // Устанавливаем пустые контроллеры для новой заметки
      // titleController.text = '';
      // contentController.text = '';
      
      // Очищаем черновик 'new', если он был сохранён ранее
      model.repository.clearDraft('new');
      
      // НЕ загружаем черновик для новой заметки - всегда открываем с пустыми контроллерами
    }
  }

  /// Загрузить черновик, если он существует
  void _loadDraftIfExists(String noteId) {
    model.repository.loadDraft(noteId).then((result) {
      result.when(
        (draft) {
          if (draft != null) {
            _draft = draft;
      _updateState(NoteEditorState(
        title: _draft.title,
        content: _draft.content,
      ));
            titleController.text = _draft.title;
            contentController.text = _draft.content;
          }
        },
        error: (_) {
          // При ошибке ничего не делаем - используем уже установленный черновик
        },
      );
    });
  }

  /// Установить параметры редактора
  @override
  void setEditorParams({
    NoteType? type,
    NoteInputSource? source,
    String? contextKey,
  }) {
    model.setEditorParams(
      type: type,
      source: source,
      contextKey: contextKey,
    );
  }

  /// Обновить состояние и синхронизировать с ValueNotifier
  void _updateState(NoteEditorState newState) {
    _state = newState;
    title.value = newState.title;
    content.value = newState.content;
    // ValueNotifier автоматически уведомляет слушателей
  }

  /// Обновить черновик и синхронизировать с состоянием
  void _updateDraft(DraftState newDraft, {bool skipHistory = false}) {
    // Фиксируем предыдущее состояние в истории (если не undo/redo и не пропущено)
    if (!skipHistory && !_isUndoRedoInProgress) {
      _pushUndoState(_draft);
    }
    
    _draft = newDraft;
    _updateState(NoteEditorState(
      title: newDraft.title,
      content: newDraft.content,
    ));
    
    // Autosave только если не undo/redo
    if (!_isUndoRedoInProgress) {
      _scheduleAutosave();
    }
  }

  /// Фиксировать состояние в истории undo
  /// 
  /// Вызывается контролируемо:
  /// - при начале редактирования
  /// - после paste
  /// - после voice input
  /// НЕ вызывается на каждый символ бездумно
  void _pushUndoState(DraftState state) {
    _history.push(state);
    // Очищаем redo при новом изменении
  }

  /// Запланировать autosave
  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(
      const Duration(milliseconds: 500),
      () async {
        if (!hasUnsavedChanges) return;
        await _performAutosave();
      },
    );
  }

  /// Выполнить autosave
  Future<void> _performAutosave() async {
    // Сначала сохраняем черновик
    final noteId = _note?.id ?? 'new';
    final draftResult = await model.repository.saveDraft(noteId, _draft);
    draftResult.when(
      (_) {
        // Черновик сохранён
      },
      error: (_) {
        // Ошибка сохранения черновика - не критично
      },
    );

    // Если заметка уже существует и можно сохранить, сохраняем её через saveNote с isAutosave=true
    if (_note != null && canSave) {
      try {
        await saveNote(isAutosave: true);
      } catch (e) {
        // Ошибка autosave заметки - не критично, просто логируем
        debugPrint('Autosave error: $e');
      }
    }
  }

  @override
  void updateTitle(String newTitle) {
    // Фиксируем предыдущее состояние перед изменением (для undo)
    final prevTitle = _draft.title;
    if (prevTitle != newTitle) {
      _updateDraft(_draft.copyWith(title: newTitle));
    }
    if (titleController.text != newTitle) {
      titleController.text = newTitle;
    }
  }

  @override
  void updateContent(String newContent) {
    String finalTitle = _draft.title;
    
    // Автогенерация заголовка для новой заметки
    if (_note == null && newContent.isNotEmpty) {
      final generatedTitle = NoteTitleGenerator.generateTitle(newContent);
      if (_draft.title.isEmpty || _draft.title == 'Без названия') {
        finalTitle = generatedTitle;
        titleController.text = generatedTitle;
      }
    }

    // Фиксируем предыдущее состояние перед изменением (для undo)
    final prevContent = _draft.content;
    if (prevContent != newContent) {
      _updateDraft(
        _draft.copyWith(
          content: newContent,
          title: finalTitle,
        ),
      );
    }
    
    if (contentController.text != newContent) {
      contentController.text = newContent;
    }
  }

  @override
  void undo() {
    if (!canUndo) return;

    // Захватываем позицию курсора перед undo (sticky-cursor)
    cursorAnchor.capture(contentController);

    _isUndoRedoInProgress = true;
    
    final prev = _history.undo(_draft);
    if (prev != null) {
      _draft = prev;
      _updateState(NoteEditorState(
        title: prev.title,
        content: prev.content,
      ));
      titleController.text = prev.title;
      contentController.text = prev.content;
      
      // Восстанавливаем видимость курсора после undo (sticky-cursor)
      _ensureCursorVisible();
      
      // Autosave не триггерится сразу при undo
      // Планируем autosave после задержки, чтобы дать время для возможного redo
      Future.delayed(const Duration(milliseconds: 500), () {
        _isUndoRedoInProgress = false;
        _scheduleAutosave();
      });
    } else {
      _isUndoRedoInProgress = false;
    }
  }

  @override
  void redo() {
    if (!canRedo) return;

    // Захватываем позицию курсора перед redo (sticky-cursor)
    cursorAnchor.capture(contentController);

    _isUndoRedoInProgress = true;
    
    final next = _history.redo(_draft);
    if (next != null) {
      _draft = next;
      _updateState(NoteEditorState(
        title: next.title,
        content: next.content,
      ));
      titleController.text = next.title;
      contentController.text = next.content;
      
      // Восстанавливаем видимость курсора после redo (sticky-cursor)
      _ensureCursorVisible();
      
      // Autosave не триггерится сразу при undo
      // Планируем autosave после задержки, чтобы дать время для возможного redo
      Future.delayed(const Duration(milliseconds: 500), () {
        _isUndoRedoInProgress = false;
        _scheduleAutosave();
      });
    } else {
      _isUndoRedoInProgress = false;
    }
  }


  @override
  Future<void> saveNote({bool isAutosave = false}) async {
    if (!canSave) {
      if (!canEdit) {
        snackController.addSnack(
          '⚠️ Вы редактируете зафиксированное решение. Используйте режим принудительного редактирования.',
          messageType: SnackMessageType.error,
        );
        return;
      }
      if (_draft.title.trim().isEmpty) {
        snackController.addSnack(
          'Заголовок не может быть пустым',
          messageType: SnackMessageType.error,
        );
        return;
      }
      final noteType = _note?.type ?? model.type ?? NoteType.todo;
      if (noteType == NoteType.constraint) {
        snackController.addSnack(
          '⚠️ Влияет на корректность расчёта. Требуется указать контекст.',
          messageType: SnackMessageType.error,
        );
        return;
      }
      return;
    }

    // Проверяем, что есть что сохранять
    if (_draft.title.trim().isEmpty && _draft.content.trim().isEmpty) {
      return;
    }

    try {
      final noteType = _note?.type ?? model.type ?? NoteType.todo;
      final contextKey = _note?.contextKey ?? model.contextKey;
      final finalTitle = _draft.title.trim().isEmpty
          ? NoteTitleGenerator.generateTitle(_draft.content)
          : _draft.title.trim();

      // Autosave всегда сохраняет как draft, явный Save - как saved
      final noteStatus = isAutosave ? NoteStatus.draft : NoteStatus.saved;

      final noteToSave = _note?.copyWith(
        type: noteType,
        title: finalTitle,
        content: _draft.content,
        contextKey: contextKey,
        updatedAt: DateTime.now(),
        status: noteStatus,
      ) ?? Note.create(
        type: noteType,
        title: finalTitle,
        content: _draft.content,
        contextKey: contextKey,
        status: noteStatus,
      );

      await model.saveNote(noteToSave);
      
      // Обновляем сохранённую заметку
      _note = noteToSave;
      
      // Очищаем черновик после успешного сохранения
      final noteId = noteToSave.id;
      await model.repository.clearDraft(noteId);
      
      // Autosave не показывает UI и не закрывает экран
      if (!isAutosave) {
        // Закрываем экран без уведомления - уведомление покажется на экране списка заметок
        if (context.mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      snackController.addSnack(
        'Ошибка сохранения: $e',
        messageType: SnackMessageType.error,
      );
    }
  }


  /// Генерировать имя файла по умолчанию
  String _defaultFileName(String ext) {
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final title = _draft.title.trim().isEmpty 
        ? 'note' 
        : _draft.title.trim().replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(RegExp(r'\s+'), '_');
    return '${title}_$date.$ext';
  }

  @override
  Future<void> exportMarkdown() async {
    try {
      await _exportService.exportMarkdown(
        title: _draft.title,
        content: _draft.content,
        fileName: _defaultFileName('md'),
      );
      
      snackController.addSnack(
        'Заметка экспортирована в Markdown',
        messageType: SnackMessageType.success,
      );
    } catch (e) {
      snackController.addSnack(
        'Ошибка экспорта: $e',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  Future<void> exportPdf() async {
    try {
      await _exportService.exportPdf(
        title: _draft.title,
        content: _draft.content,
        fileName: _defaultFileName('pdf'),
      );
      
      snackController.addSnack(
        'Заметка экспортирована в PDF',
        messageType: SnackMessageType.success,
      );
    } catch (e) {
      snackController.addSnack(
        'Ошибка экспорта: $e',
        messageType: SnackMessageType.error,
      );
    }
  }

  @override
  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'Только что';
    }
  }

  @override
  void goBack() {
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void closeDialog() {
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Future<bool> onTryClose() async {
    if (!hasUnsavedChanges) {
      return true;
    }

    // Показываем диалог подтверждения закрытия
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 360,
            ),
            child: Material(
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              color: theme.dialogBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Несохранённые изменения',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'У вас есть несохранённые изменения. Сохранить перед закрытием?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Отмена'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: const Text('Отменить изменения'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () async {
                        await saveNote();
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      },
                      child: const Text('Сохранить'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  @override
  Future<void> loadNoteById(String noteId) async {
    final result = await model.repository.getNoteById(noteId);
    result.when(
      (note) {
        if (note != null) {
          setNote(note);
        }
      },
      error: (_) {
        snackController.addSnack(
          'Не удалось загрузить заметку',
          messageType: SnackMessageType.error,
        );
      },
    );
  }

  // Voice input intentionally removed.

  /// Автоскролл к позиции курсора (для длинных заметок)
  /// 
  /// В Field Mode всегда прокручивает к концу (jumpTo для мгновенного скролла).
  /// @deprecated Используйте _ensureCursorVisible() для sticky-cursor функциональности
  void _scrollToCursor() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!contentScrollController.hasClients) return;

      final maxScroll = contentScrollController.position.maxScrollExtent;
      if (maxScroll > 0) {
        if (_isFieldMode) {
          // В Field Mode - мгновенный скролл к концу
          contentScrollController.jumpTo(maxScroll);
        } else {
          // В обычном режиме - плавная анимация
          contentScrollController.animateTo(
            maxScroll,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  /// Восстановить видимость курсора (sticky-cursor)
  /// 
  /// Использует Scrollable.ensureVisible через GlobalKey.
  /// Не работает, если пользователь сам скроллит (через 1.5 сек после ручного скролла снова включается).
  /// 
  /// В Field Mode: якорь внизу (alignment: 1.0)
  /// В обычном режиме: якорь в центре (alignment: 0.5)
  @override
  void ensureCursorVisible() {
    // Не восстанавливаем видимость, если пользователь сам скроллит
    if (_userScrolled) {
      return;
    }

    final context = _textFieldKey?.currentContext;
    if (context == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final renderObject = context.findRenderObject();
      if (renderObject == null) return;

      // Разные alignment для Field Mode и Normal Mode
      final alignment = _isFieldMode ? 1.0 : 0.5;

      Scrollable.ensureVisible(
        context,
        alignment: alignment,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    });
  }

  /// Восстановить видимость курсора после программных изменений (sticky-cursor).
  /// 
  /// Внутренний метод, вызывающий публичный ensureCursorVisible().
  void _ensureCursorVisible() {
    ensureCursorVisible();
  }

  // Voice input intentionally removed.
  // Reasons:
  // - Huawei devices without GMS
  // - APK size constraints
  // - Runtime download not allowed
  // Decision: product does NOT support voice input.
  
  // Voice input intentionally removed.
  // Метод оставлен для совместимости, но не является частью интерфейса
  Future<void> onVoiceInputPressed() async {
    // Voice input intentionally removed.
  }

  void onMicLongPressStart(LongPressStartDetails details) {
    // Voice input intentionally removed.
  }

  void onMicLongPressMove(LongPressMoveUpdateDetails details) {
    // Voice input intentionally removed.
  }

  void onMicLongPressEnd(LongPressEndDetails details) {
    // Voice input intentionally removed.
  }

  void toggleRecording() {
    // Voice input intentionally removed.
  }

}
