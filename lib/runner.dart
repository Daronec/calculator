import 'dart:async';

import 'package:calc/config/environment/environment.dart';
import 'package:flutter/material.dart';

import 'package:calc/features/app/app_flow.dart';
import 'package:calc/features/app/di/app_scope_register.dart';
import 'package:calc/util/system_chrome_util.dart';

/// App launch.
Future<void> run(Environment env) async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await SystemChromeUtil.disableSeamlessUI();
      SystemChromeUtil.setDefaultSystemUIOverlayStyle();

      await _runApp(env);
    },
    (error, stacktrace) {
      debugPrint(error.toString());
    },
  );
}

Future<void> _runApp(Environment env) async {
  const scopeRegister = AppScopeRegister();
  final scope = await scopeRegister.createScope(env);

  runApp(AppFlow(appScope: scope));
}
