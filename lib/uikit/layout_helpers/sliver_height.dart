import 'package:flutter/material.dart';

/// {@template sliver_height.dart}
/// Layout helper for creating vertical inset inside vertical [CustomScrollView] and similar widgets.
/// {@endtemplate}
class SliverHeight extends StatelessWidget {
  /// {@macro sliver_height.dart}
  const SliverHeight(this.height, {super.key});

  /// Height of inset.
  final double height;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(child: SizedBox(height: height));
  }
}
