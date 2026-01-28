import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/core/domain/entities/calculation_history_item.dart';
import 'package:calc/features/calculator/presentation/screens/history/history_wm.dart';
import 'package:calc/features/calculator/presentation/widgets/history_item_widget.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

/// {@template history_screen.class}
/// HistoryScreen - экран истории вычислений.
/// {@endtemplate}
@RoutePage()
class HistoryScreen extends BaseWidget<IHistoryWM> {
  /// {@macro history_screen.class}
  HistoryScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultHistoryWMFactory,
  }) : super(wmFactory) {
    debugPrint('HistoryScreen: constructor called');
  }

  @override
  Widget buildDesktop(IHistoryWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(IHistoryWM wm) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text(
            'История вычислений',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.deepPurple[800],
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => wm.onBackPressed(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.white),
              onPressed: () => wm.onClearHistoryPressed(),
            ),
          ],
        ),
        body: ValueListenableBuilder<List<CalculationHistoryItem>>(
          valueListenable: wm.history,
          builder: (context, history, child) {
            if (history.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const Height(16),
                    Text(
                      'История пуста',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    const Height(8),
                    Text(
                      'Выполните вычисления, чтобы увидеть их здесь',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return HistoryItemWidget(
                  item: item,
                  wm: wm,
                );
              },
            );
          },
        ),
      ),
    );
  }


}
