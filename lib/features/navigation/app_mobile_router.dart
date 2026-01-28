import 'package:auto_route/auto_route.dart';
import 'package:calc/features/navigation/app_router.dart';

import 'app_route_paths.dart';

/// Mobile router implementation.
class AppMobileRouter extends AppRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: MainFlowRoute.page,
      path: AppRoutePaths.home,
      initial: true,
      children: [
        AutoRoute(
          path: AppRoutePaths.calculatorFlow,
          page: CalculatorFlowRoute.page,
          initial: true,
          children: [
            AutoRoute(
              path: AppRoutePaths.calculatorScreen,
              page: CalculatorRoute.page,
            ),
          ],
        ),
        AutoRoute(
          path: AppRoutePaths.calculationsFlow,
          page: CalculationsFlowRoute.page,
          children: [
            AutoRoute(
              path: '',
              page: CalculationsCategoriesRoute.page,
              initial: true,
            ),
            AutoRoute(path: 'calculation', page: CalculationRoute.page),
          ],
        ),
        AutoRoute(
          path: AppRoutePaths.notebookFlow,
          page: NotebookFlowRoute.page,
          children: [
            AutoRoute(
              path: AppRoutePaths.notebookScreen,
              page: NotebookRoute.page,
              initial: true,
            ),
            AutoRoute(
              path: AppRoutePaths.noteEditorScreen,
              page: NoteEditorRoute.page,
            ),
          ],
        ),
      ],
    ),

    AutoRoute(
      path: AppRoutePaths.historyFlow,
      page: HistoryFlowRoute.page,
      children: [
        AutoRoute(path: AppRoutePaths.historyScreen, page: HistoryRoute.page),
      ],
    ),

    AutoRoute(
      path: AppRoutePaths.paperlessTapeFlow,
      page: PaperlessTapeFlowRoute.page,
      children: [
        AutoRoute(path: AppRoutePaths.paperlessTapeScreen, page: PaperlessTapeRoute.page),
      ],
    ),

    AutoRoute(
      path: '/${AppRoutePaths.measurementSettingsScreen}',
      page: MeasurementSettingsRoute.page,
    ),

    AutoRoute(
      path: '/${AppRoutePaths.settingsScreen}',
      page: SettingsRoute.page,
    ),

    RedirectRoute(path: '*', redirectTo: AppRoutePaths.home),
  ];

  /// Constructor.
  AppMobileRouter({super.navigatorKey});
}
