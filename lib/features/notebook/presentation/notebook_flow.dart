import 'package:auto_route/auto_route.dart';
import 'package:calc/features/notebook/di/notebook_scope.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template notebook_flow.class}
/// Точка входа в фичу Блокнот.
/// {@endtemplate}
@RoutePage(name: 'NotebookFlowRoute')
class NotebookFlow extends StatelessWidget implements AutoRouteWrapper {
  /// {@macro notebook_flow.class}
  const NotebookFlow({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    // Создаём NotebookScope асинхронно (загружает SpeechMode из SharedPreferences)
    // Используем FutureBuilder + Provider для асинхронной инициализации
    return FutureBuilder<INotebookScope>(
      future: NotebookScope.createAsync(context),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Provider<INotebookScope>(
            create: (_) => snapshot.data!,
            dispose: (_, scope) => scope.dispose(),
            child: this,
          );
        }
        // Показываем индикатор загрузки пока создаётся scope
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return const AutoRouter();
  }
}
