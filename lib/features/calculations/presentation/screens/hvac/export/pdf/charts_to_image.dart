import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// {@template charts_to_image.class}
/// Утилита для конвертации графиков в изображения.
/// 
/// Использует стандартный Flutter-паттерн:
/// CustomPainter → PictureRecorder → toImage → ByteData → PNG
/// 
/// Один и тот же график используется для:
/// - экрана
/// - PDF
/// - экспорта
/// {@endtemplate}
class ChartsToImage {
  /// Конвертировать CustomPainter в PNG изображение
  /// 
  /// [painter] — CustomPainter для отрисовки
  /// [width] — ширина изображения (пиксели)
  /// [height] — высота изображения (пиксели)
  /// 
  /// Возвращает PNG изображение в виде Uint8List.
  static Future<Uint8List> painterToPng({
    required CustomPainter painter,
    required double width,
    required double height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    painter.paint(canvas, Size(width, height));

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData == null) {
      // Используем английский текст по умолчанию, так как это техническая ошибка
      // В будущем можно передавать локализацию через параметры
      throw StateError('Failed to convert chart to image');
    }

    return byteData.buffer.asUint8List();
  }
}

