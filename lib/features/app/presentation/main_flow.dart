import 'package:auto_route/auto_route.dart';
import 'package:calc/features/app/di/app_scope.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/shared/services/ad_display_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template main_flow.class}
/// Главный экран с нижней панелью навигации.
/// {@endtemplate}
@RoutePage(name: 'MainFlowRoute')
class MainFlow extends StatefulWidget {
  /// {@macro main_flow.class}
  const MainFlow({super.key});

  @override
  State<MainFlow> createState() => _MainFlowState();
}

class _MainFlowState extends State<MainFlow> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Инициализируем индекс на основе текущего маршрута
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _currentIndex = _getCurrentIndex(context);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const AutoRouter(),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  /// Строит нижнюю панель навигации
  Widget _buildBottomNavigationBar(BuildContext context) {
    debugPrint('MainFlow: _buildBottomNavigationBar вызван с currentIndex: $_currentIndex');
    
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const SizedBox.shrink();
    }
    
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentIndex,
      onTap: (index) => _onTabTapped(context, index),
      // Явно задаем цвета для тестирования
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.calculate),
          label: localizations.calculatorTab,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.swap_horiz),
          label: localizations.calculationsTab,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.note_add),
          label: localizations.notebookTab,
        ),
      ],
    );
  }

  /// Получает текущий индекс вкладки
  int _getCurrentIndex(BuildContext context) {
    final currentRoute = context.router.current.name;
    debugPrint('MainFlow: текущий маршрут: $currentRoute');
    
    switch (currentRoute) {
      case 'CalculatorFlowRoute':
        debugPrint('MainFlow: выбран индекс 0 (Калькулятор)');
        return 0;
      case 'CalculationsFlowRoute':
        debugPrint('MainFlow: выбран индекс 1 (Расчёты)');
        return 1;
      case 'NotebookFlowRoute':
        debugPrint('MainFlow: выбран индекс 2 (Блокнот)');
        return 2;
      default:
        debugPrint('MainFlow: маршрут не найден, возвращаем 0');
        return 0;
    }
  }

  /// Обработчик нажатия на вкладку
  void _onTabTapped(BuildContext context, int index) {
    debugPrint('MainFlow: нажата вкладка с индексом: $index');
    
    // Сначала обновляем локальное состояние
    setState(() {
      _currentIndex = index;
    });
    
    // Показ рекламы при переключении таба (не блокируем навигацию)
    try {
      final appScope = Provider.of<IAppScope>(context, listen: false);
      AdDisplayService()
          .handleTabClick(index, appScope.env)
          .catchError((error) {
            debugPrint('❌ MainFlow: Ошибка показа рекламы: $error');
          });
    } catch (e) {
      debugPrint('⚠️ MainFlow: Не удалось получить AppScope: $e');
    }
    
    // Затем выполняем навигацию
    switch (index) {
      case 0:
        debugPrint('MainFlow: переход на CalculatorFlowRoute');
        context.router.navigate(const CalculatorFlowRoute());
        break;
      case 1:
        debugPrint('MainFlow: переход на CalculationsFlowRoute');
        context.router.navigate(const CalculationsFlowRoute());
        break;
      case 2:
        debugPrint('MainFlow: переход на NotebookFlowRoute');
        context.router.navigate(const NotebookFlowRoute());
        break;
    }
  }
}
