import 'package:calc/config/environment/build_type.dart';
import 'package:calc/config/environment/environment.dart';
import 'package:calc/runner.dart';

/// Main entry point of app.
void main() {
  run(
    const Environment(
      buildType: BuildType.dev,
    ),
  ).ignore();
}