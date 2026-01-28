import 'package:calc/common/utils/disposable_object/disposable_object.dart';
import 'package:calc/common/utils/disposable_object/i_disposable_object.dart';
import 'package:calc/features/app/di/app_scope.dart';
import 'package:calc/features/notebook/data/repositories/notebook_repository.dart';
import 'package:calc/features/notebook/data/services/system_note_export_service.dart';
import 'package:calc/features/notebook/domain/repositories/i_notebook_repository.dart';
import 'package:calc/features/notebook/domain/services/journal_pdf_service.dart';
import 'package:calc/features/notebook/domain/services/note_export_service.dart';
import 'package:calc/features/notebook/domain/services/no_speech_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template notebook_scope.class}
/// Implementation of [INotebookScope].
/// {@endtemplate}
final class NotebookScope extends DisposableObject implements INotebookScope {
  @override
  final INotebookRepository repository;

  @override
  final NoSpeechService speechService;

  @override
  final JournalPdfService journalPdfService;

  @override
  final NoteExportService noteExportService;

  /// Factory constructor for [INotebookScope].
  /// 
  /// Voice input intentionally removed.
  /// Reasons:
  /// - Huawei devices without GMS
  /// - APK size constraints
  /// - Runtime download not allowed
  /// Decision: product does NOT support voice input.
  factory NotebookScope.create(BuildContext context) {
    final appScope = context.read<IAppScope>();

    final repository = NotebookRepository(
      sharedPreferences: appScope.sharedPreferences,
      logWriter: appScope.logger,
    );

    // Voice input intentionally removed - using NoSpeechService stub
    final speechService = NoSpeechService();

    // Создаём JournalPdfService
    final journalPdfService = JournalPdfService();

    // Создаём NoteExportService
    final noteExportService = SystemNoteExportService();

    return NotebookScope(
      repository,
      speechService,
      journalPdfService,
      noteExportService,
    );
  }

  /// Асинхронное создание NotebookScope (синхронная версия для обратной совместимости).
  /// 
  /// Voice input intentionally removed.
  static Future<NotebookScope> createAsync(BuildContext context) async {
    return NotebookScope.create(context);
  }

  /// {@macro notebook_scope.class}
  NotebookScope(
    this.repository,
    this.speechService,
    this.journalPdfService,
    this.noteExportService,
  );

  @override
  void dispose() {
    speechService.dispose();
    super.dispose();
  }
}

/// Scope dependencies of the Notebook feature.
abstract interface class INotebookScope implements IDisposableObject {
  /// NotebookRepository.
  INotebookRepository get repository;

  /// SpeechService для голосового ввода (заглушка - голосовой ввод отключен).
  /// Voice input intentionally removed.
  NoSpeechService get speechService;

  /// JournalPdfService для экспорта журнала.
  JournalPdfService get journalPdfService;

  /// NoteExportService для экспорта заметок.
  NoteExportService get noteExportService;
}
