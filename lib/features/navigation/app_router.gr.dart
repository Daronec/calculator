// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

abstract class _$AppRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    CalculationRoute.name: (routeData) {
      final args = routeData.argsAs<CalculationRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalculationScreen(
          key: args.key,
          subcategory: args.subcategory,
          wmFactory: args.wmFactory,
        ),
      );
    },
    CalculationsCategoriesRoute.name: (routeData) {
      final args = routeData.argsAs<CalculationsCategoriesRouteArgs>(
          orElse: () => const CalculationsCategoriesRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalculationsCategoriesScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    CalculationsFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const CalculationsFlow()),
      );
    },
    CalculatorFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const CalculatorFlow()),
      );
    },
    CalculatorRunnerRoute.name: (routeData) {
      final args = routeData.argsAs<CalculatorRunnerRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalculatorRunnerScreen(
          key: args.key,
          calculator: args.calculator,
        ),
      );
    },
    CalculatorRoute.name: (routeData) {
      final args = routeData.argsAs<CalculatorRouteArgs>(
          orElse: () => const CalculatorRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalculatorScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    CalculatorsCategoriesRoute.name: (routeData) {
      final args = routeData.argsAs<CalculatorsCategoriesRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalculatorsCategoriesScreen(
          key: args.key,
          category: args.category,
        ),
      );
    },
    FanCatalogRoute.name: (routeData) {
      final args = routeData.argsAs<FanCatalogRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: FanCatalogScreen(
          key: args.key,
          results: args.results,
          request: args.request,
        ),
      );
    },
    HistoryFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const HistoryFlow()),
      );
    },
    HistoryRoute.name: (routeData) {
      final args = routeData.argsAs<HistoryRouteArgs>(
          orElse: () => const HistoryRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: HistoryScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    MainFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MainFlow(),
      );
    },
    MeasurementSettingsRoute.name: (routeData) {
      final args = routeData.argsAs<MeasurementSettingsRouteArgs>(
          orElse: () => const MeasurementSettingsRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: MeasurementSettingsScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    NoteEditorRoute.name: (routeData) {
      final args = routeData.argsAs<NoteEditorRouteArgs>(
          orElse: () => const NoteEditorRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NoteEditorScreen(
          key: args.key,
          noteId: args.noteId,
          type: args.type,
          contextKey: args.contextKey,
          source: args.source,
          forceEdit: args.forceEdit,
          onNoteSaved: args.onNoteSaved,
        ),
      );
    },
    NotebookFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const NotebookFlow()),
      );
    },
    NotebookRoute.name: (routeData) {
      final args = routeData.argsAs<NotebookRouteArgs>(
          orElse: () => const NotebookRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NotebookScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    PaperlessTapeFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const PaperlessTapeFlow()),
      );
    },
    PaperlessTapeRoute.name: (routeData) {
      final args = routeData.argsAs<PaperlessTapeRouteArgs>(
          orElse: () => const PaperlessTapeRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PaperlessTapeScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    SettingsRoute.name: (routeData) {
      final args = routeData.argsAs<SettingsRouteArgs>(
          orElse: () => const SettingsRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SettingsScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    UnitConverterFlowRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WrappedRoute(child: const UnitConverterFlow()),
      );
    },
    UnitConverterRoute.name: (routeData) {
      final args = routeData.argsAs<UnitConverterRouteArgs>(
          orElse: () => const UnitConverterRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: UnitConverterScreen(
          key: args.key,
          wmFactory: args.wmFactory,
        ),
      );
    },
    WorkingPointRoute.name: (routeData) {
      final args = routeData.argsAs<WorkingPointRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: WorkingPointScreen(
          key: args.key,
          data: args.data,
        ),
      );
    },
  };
}

/// generated route for
/// [CalculationScreen]
class CalculationRoute extends PageRouteInfo<CalculationRouteArgs> {
  CalculationRoute({
    Key? key,
    required CalculationSubcategory subcategory,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultCalculationWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          CalculationRoute.name,
          args: CalculationRouteArgs(
            key: key,
            subcategory: subcategory,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'CalculationRoute';

  static const PageInfo<CalculationRouteArgs> page =
      PageInfo<CalculationRouteArgs>(name);
}

class CalculationRouteArgs {
  const CalculationRouteArgs({
    this.key,
    required this.subcategory,
    this.wmFactory = defaultCalculationWMFactory,
  });

  final Key? key;

  final CalculationSubcategory subcategory;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'CalculationRouteArgs{key: $key, subcategory: $subcategory, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [CalculationsCategoriesScreen]
class CalculationsCategoriesRoute
    extends PageRouteInfo<CalculationsCategoriesRouteArgs> {
  CalculationsCategoriesRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultCalculationsCategoriesWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          CalculationsCategoriesRoute.name,
          args: CalculationsCategoriesRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'CalculationsCategoriesRoute';

  static const PageInfo<CalculationsCategoriesRouteArgs> page =
      PageInfo<CalculationsCategoriesRouteArgs>(name);
}

class CalculationsCategoriesRouteArgs {
  const CalculationsCategoriesRouteArgs({
    this.key,
    this.wmFactory = defaultCalculationsCategoriesWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'CalculationsCategoriesRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [CalculationsFlow]
class CalculationsFlowRoute extends PageRouteInfo<void> {
  const CalculationsFlowRoute({List<PageRouteInfo>? children})
      : super(
          CalculationsFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'CalculationsFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [CalculatorFlow]
class CalculatorFlowRoute extends PageRouteInfo<void> {
  const CalculatorFlowRoute({List<PageRouteInfo>? children})
      : super(
          CalculatorFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'CalculatorFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [CalculatorRunnerScreen]
class CalculatorRunnerRoute extends PageRouteInfo<CalculatorRunnerRouteArgs> {
  CalculatorRunnerRoute({
    Key? key,
    required Calculator calculator,
    List<PageRouteInfo>? children,
  }) : super(
          CalculatorRunnerRoute.name,
          args: CalculatorRunnerRouteArgs(
            key: key,
            calculator: calculator,
          ),
          initialChildren: children,
        );

  static const String name = 'CalculatorRunnerRoute';

  static const PageInfo<CalculatorRunnerRouteArgs> page =
      PageInfo<CalculatorRunnerRouteArgs>(name);
}

class CalculatorRunnerRouteArgs {
  const CalculatorRunnerRouteArgs({
    this.key,
    required this.calculator,
  });

  final Key? key;

  final Calculator calculator;

  @override
  String toString() {
    return 'CalculatorRunnerRouteArgs{key: $key, calculator: $calculator}';
  }
}

/// generated route for
/// [CalculatorScreen]
class CalculatorRoute extends PageRouteInfo<CalculatorRouteArgs> {
  CalculatorRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultCalculatorWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          CalculatorRoute.name,
          args: CalculatorRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'CalculatorRoute';

  static const PageInfo<CalculatorRouteArgs> page =
      PageInfo<CalculatorRouteArgs>(name);
}

class CalculatorRouteArgs {
  const CalculatorRouteArgs({
    this.key,
    this.wmFactory = defaultCalculatorWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'CalculatorRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [CalculatorsCategoriesScreen]
class CalculatorsCategoriesRoute
    extends PageRouteInfo<CalculatorsCategoriesRouteArgs> {
  CalculatorsCategoriesRoute({
    Key? key,
    required CalculatorCategory category,
    List<PageRouteInfo>? children,
  }) : super(
          CalculatorsCategoriesRoute.name,
          args: CalculatorsCategoriesRouteArgs(
            key: key,
            category: category,
          ),
          initialChildren: children,
        );

  static const String name = 'CalculatorsCategoriesRoute';

  static const PageInfo<CalculatorsCategoriesRouteArgs> page =
      PageInfo<CalculatorsCategoriesRouteArgs>(name);
}

class CalculatorsCategoriesRouteArgs {
  const CalculatorsCategoriesRouteArgs({
    this.key,
    required this.category,
  });

  final Key? key;

  final CalculatorCategory category;

  @override
  String toString() {
    return 'CalculatorsCategoriesRouteArgs{key: $key, category: $category}';
  }
}

/// generated route for
/// [FanCatalogScreen]
class FanCatalogRoute extends PageRouteInfo<FanCatalogRouteArgs> {
  FanCatalogRoute({
    Key? key,
    required List<FanSelectionResult> results,
    required FanSelectionRequest request,
    List<PageRouteInfo>? children,
  }) : super(
          FanCatalogRoute.name,
          args: FanCatalogRouteArgs(
            key: key,
            results: results,
            request: request,
          ),
          initialChildren: children,
        );

  static const String name = 'FanCatalogRoute';

  static const PageInfo<FanCatalogRouteArgs> page =
      PageInfo<FanCatalogRouteArgs>(name);
}

class FanCatalogRouteArgs {
  const FanCatalogRouteArgs({
    this.key,
    required this.results,
    required this.request,
  });

  final Key? key;

  final List<FanSelectionResult> results;

  final FanSelectionRequest request;

  @override
  String toString() {
    return 'FanCatalogRouteArgs{key: $key, results: $results, request: $request}';
  }
}

/// generated route for
/// [HistoryFlow]
class HistoryFlowRoute extends PageRouteInfo<void> {
  const HistoryFlowRoute({List<PageRouteInfo>? children})
      : super(
          HistoryFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'HistoryFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [HistoryScreen]
class HistoryRoute extends PageRouteInfo<HistoryRouteArgs> {
  HistoryRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultHistoryWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          HistoryRoute.name,
          args: HistoryRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'HistoryRoute';

  static const PageInfo<HistoryRouteArgs> page =
      PageInfo<HistoryRouteArgs>(name);
}

class HistoryRouteArgs {
  const HistoryRouteArgs({
    this.key,
    this.wmFactory = defaultHistoryWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'HistoryRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [MainFlow]
class MainFlowRoute extends PageRouteInfo<void> {
  const MainFlowRoute({List<PageRouteInfo>? children})
      : super(
          MainFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'MainFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [MeasurementSettingsScreen]
class MeasurementSettingsRoute
    extends PageRouteInfo<MeasurementSettingsRouteArgs> {
  MeasurementSettingsRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultMeasurementSettingsWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          MeasurementSettingsRoute.name,
          args: MeasurementSettingsRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'MeasurementSettingsRoute';

  static const PageInfo<MeasurementSettingsRouteArgs> page =
      PageInfo<MeasurementSettingsRouteArgs>(name);
}

class MeasurementSettingsRouteArgs {
  const MeasurementSettingsRouteArgs({
    this.key,
    this.wmFactory = defaultMeasurementSettingsWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'MeasurementSettingsRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [NoteEditorScreen]
class NoteEditorRoute extends PageRouteInfo<NoteEditorRouteArgs> {
  NoteEditorRoute({
    Key? key,
    String? noteId,
    NoteType? type,
    String? contextKey,
    NoteInputSource source = NoteInputSource.manual,
    bool forceEdit = false,
    void Function()? onNoteSaved,
    List<PageRouteInfo>? children,
  }) : super(
          NoteEditorRoute.name,
          args: NoteEditorRouteArgs(
            key: key,
            noteId: noteId,
            type: type,
            contextKey: contextKey,
            source: source,
            forceEdit: forceEdit,
            onNoteSaved: onNoteSaved,
          ),
          initialChildren: children,
        );

  static const String name = 'NoteEditorRoute';

  static const PageInfo<NoteEditorRouteArgs> page =
      PageInfo<NoteEditorRouteArgs>(name);
}

class NoteEditorRouteArgs {
  const NoteEditorRouteArgs({
    this.key,
    this.noteId,
    this.type,
    this.contextKey,
    this.source = NoteInputSource.manual,
    this.forceEdit = false,
    this.onNoteSaved,
  });

  final Key? key;

  final String? noteId;

  final NoteType? type;

  final String? contextKey;

  final NoteInputSource source;

  final bool forceEdit;

  final void Function()? onNoteSaved;

  @override
  String toString() {
    return 'NoteEditorRouteArgs{key: $key, noteId: $noteId, type: $type, contextKey: $contextKey, source: $source, forceEdit: $forceEdit, onNoteSaved: $onNoteSaved}';
  }
}

/// generated route for
/// [NotebookFlow]
class NotebookFlowRoute extends PageRouteInfo<void> {
  const NotebookFlowRoute({List<PageRouteInfo>? children})
      : super(
          NotebookFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'NotebookFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [NotebookScreen]
class NotebookRoute extends PageRouteInfo<NotebookRouteArgs> {
  NotebookRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultNotebookWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          NotebookRoute.name,
          args: NotebookRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'NotebookRoute';

  static const PageInfo<NotebookRouteArgs> page =
      PageInfo<NotebookRouteArgs>(name);
}

class NotebookRouteArgs {
  const NotebookRouteArgs({
    this.key,
    this.wmFactory = defaultNotebookWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'NotebookRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [PaperlessTapeFlow]
class PaperlessTapeFlowRoute extends PageRouteInfo<void> {
  const PaperlessTapeFlowRoute({List<PageRouteInfo>? children})
      : super(
          PaperlessTapeFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'PaperlessTapeFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [PaperlessTapeScreen]
class PaperlessTapeRoute extends PageRouteInfo<PaperlessTapeRouteArgs> {
  PaperlessTapeRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultPaperlessTapeWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          PaperlessTapeRoute.name,
          args: PaperlessTapeRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'PaperlessTapeRoute';

  static const PageInfo<PaperlessTapeRouteArgs> page =
      PageInfo<PaperlessTapeRouteArgs>(name);
}

class PaperlessTapeRouteArgs {
  const PaperlessTapeRouteArgs({
    this.key,
    this.wmFactory = defaultPaperlessTapeWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'PaperlessTapeRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<SettingsRouteArgs> {
  SettingsRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultSettingsWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          SettingsRoute.name,
          args: SettingsRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'SettingsRoute';

  static const PageInfo<SettingsRouteArgs> page =
      PageInfo<SettingsRouteArgs>(name);
}

class SettingsRouteArgs {
  const SettingsRouteArgs({
    this.key,
    this.wmFactory = defaultSettingsWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'SettingsRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [UnitConverterFlow]
class UnitConverterFlowRoute extends PageRouteInfo<void> {
  const UnitConverterFlowRoute({List<PageRouteInfo>? children})
      : super(
          UnitConverterFlowRoute.name,
          initialChildren: children,
        );

  static const String name = 'UnitConverterFlowRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [UnitConverterScreen]
class UnitConverterRoute extends PageRouteInfo<UnitConverterRouteArgs> {
  UnitConverterRoute({
    Key? key,
    WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
            BuildContext)
        wmFactory = defaultUnitConverterWMFactory,
    List<PageRouteInfo>? children,
  }) : super(
          UnitConverterRoute.name,
          args: UnitConverterRouteArgs(
            key: key,
            wmFactory: wmFactory,
          ),
          initialChildren: children,
        );

  static const String name = 'UnitConverterRoute';

  static const PageInfo<UnitConverterRouteArgs> page =
      PageInfo<UnitConverterRouteArgs>(name);
}

class UnitConverterRouteArgs {
  const UnitConverterRouteArgs({
    this.key,
    this.wmFactory = defaultUnitConverterWMFactory,
  });

  final Key? key;

  final WidgetModel<ElementaryWidget<IWidgetModel>, ElementaryModel> Function(
      BuildContext) wmFactory;

  @override
  String toString() {
    return 'UnitConverterRouteArgs{key: $key, wmFactory: $wmFactory}';
  }
}

/// generated route for
/// [WorkingPointScreen]
class WorkingPointRoute extends PageRouteInfo<WorkingPointRouteArgs> {
  WorkingPointRoute({
    Key? key,
    required WorkingPointData data,
    List<PageRouteInfo>? children,
  }) : super(
          WorkingPointRoute.name,
          args: WorkingPointRouteArgs(
            key: key,
            data: data,
          ),
          initialChildren: children,
        );

  static const String name = 'WorkingPointRoute';

  static const PageInfo<WorkingPointRouteArgs> page =
      PageInfo<WorkingPointRouteArgs>(name);
}

class WorkingPointRouteArgs {
  const WorkingPointRouteArgs({
    this.key,
    required this.data,
  });

  final Key? key;

  final WorkingPointData data;

  @override
  String toString() {
    return 'WorkingPointRouteArgs{key: $key, data: $data}';
  }
}
