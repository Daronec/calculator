import 'duct_section.dart';

/// {@template duct_network.class}
/// Сеть воздуховодов.
/// 
/// Представляет граф воздуховодов как набор веток.
/// Каждая ветка - путь от вентилятора до решётки.
/// {@endtemplate}
class DuctNetwork {
  /// Ветки сети воздуховодов
  /// 
  /// Каждая ветка - список участков от вентилятора до решётки.
  final List<List<DuctSection>> branches;

  /// {@macro duct_network.class}
  const DuctNetwork(this.branches);
}

