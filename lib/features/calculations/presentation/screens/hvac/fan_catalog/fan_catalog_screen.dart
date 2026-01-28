import 'package:auto_route/auto_route.dart';
import 'package:calc/core/hvac/equipment/fan_selection_request.dart';
import 'package:calc/core/hvac/equipment/fan_selection_result.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/fan_catalog/fan_catalog_wm.dart';
import 'package:calc/features/calculations/presentation/screens/hvac/fan_catalog/widgets/fan_card.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template fan_catalog_screen.class}
/// Экран каталога вентиляторов.
/// 
/// Показывает список подходящих и неподходящих вентиляторов.
/// Все расчёты уже выполнены в FanSelector.
/// {@endtemplate}
@RoutePage()
class FanCatalogScreen extends StatelessWidget {
  /// Результаты подбора вентиляторов
  final List<FanSelectionResult> results;

  /// Требования для подбора (нужны для графика)
  final FanSelectionRequest request;

  /// {@macro fan_catalog_screen.class}
  const FanCatalogScreen({
    super.key,
    required this.results,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fanCatalog),
      ),
      body: ChangeNotifierProvider(
        create: (_) => FanCatalogWM(results),
        child: _FanCatalogBody(request: request),
      ),
    );
  }
}

/// Тело экрана каталога
class _FanCatalogBody extends StatelessWidget {
  final FanSelectionRequest request;

  const _FanCatalogBody({required this.request});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final wm = context.watch<FanCatalogWM>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (wm.suitable.isNotEmpty) ...[
          Text(
            l10n.suitableFans,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...wm.suitable.map((result) => FanCard(result, request: request)),
        ],
        if (wm.unsuitable.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            l10n.unsuitableFans,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...wm.unsuitable.map((result) => FanCard(result, request: request)),
        ],
        if (wm.results.isEmpty) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(l10n.fansNotFound),
            ),
          ),
        ],
      ],
    );
  }
}

