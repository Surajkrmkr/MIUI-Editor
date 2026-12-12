import 'package:flutter/material.dart';

import 'builtin_widget_styles.dart' show ClockSetPreset;
import 'element_widget.dart';

const double kInfoSetRatio = 2340 / 600;

/// Builder helper for assembling weather and battery widget sets.
class InfoSetBuilder {
  InfoSetBuilder(this.prefix, this.shift);

  final String prefix;
  final double shift;
  final elements = <LockElement>[];
  var _n = 0;

  String get _id => '$prefix${++_n}';

  void rect(
    double dx,
    double dy,
    double w,
    double h, {
    double r = 0,
    Color fill = const Color(0x00000000),
    Color line = const Color(0x00000000),
    double lineW = 0,
    double angle = 0,
  }) => elements.add(
    LockElement(
      type: ElementType.rectangleShape,
      instanceId: _id,
      dx: dx,
      dy: dy + shift,
      width: w * kInfoSetRatio,
      height: h * kInfoSetRatio,
      radius: r * kInfoSetRatio,
      color: line,
      colorSecondary: fill,
      shapeStrokeWidth: lineW * kInfoSetRatio,
      angle: angle,
    ),
  );

  void disc(
    double dx,
    double dy,
    double d, {
    Color fill = const Color(0x00000000),
    Color line = const Color(0x00000000),
    double lineW = 0,
  }) => elements.add(
    LockElement(
      type: ElementType.circleShape,
      instanceId: _id,
      dx: dx,
      dy: dy + shift,
      width: d * kInfoSetRatio,
      height: d * kInfoSetRatio,
      color: line,
      colorSecondary: fill,
      shapeStrokeWidth: lineW * kInfoSetRatio,
    ),
  );

  void arc(
    double dx,
    double dy,
    double d,
    double w, {
    required Color color,
    Color? track,
    double start = -90,
    double sweep = 360,
    ArcProgressSource source = ArcProgressSource.battery,
  }) => elements.add(
    LockElement(
      type: ElementType.arcShape,
      instanceId: _id,
      dx: dx,
      dy: dy + shift,
      width: d * kInfoSetRatio,
      height: d * kInfoSetRatio,
      shapeStrokeWidth: w * kInfoSetRatio,
      startAngle: start,
      sweepAngle: sweep,
      progressSource: source,
      color: color,
      colorSecondary: track ?? color.withValues(alpha: .22),
    ),
  );

  void bar(
    double dx,
    double dy,
    double w,
    double h, {
    required Color color,
    Color? track,
    ArcProgressSource source = ArcProgressSource.battery,
  }) => elements.add(
    LockElement(
      type: ElementType.rectangleShape,
      instanceId: _id,
      dx: dx,
      dy: dy + shift,
      width: w * kInfoSetRatio,
      height: h * kInfoSetRatio,
      radius: h / 2 * kInfoSetRatio,
      shapeStrokeWidth: 0,
      progressSource: source,
      color: color,
      colorSecondary: track ?? color.withValues(alpha: .25),
    ),
  );

  void text(
    ElementType type,
    double dx,
    double dy,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w600,
    String instanceId = '',
    String? font,
  }) => elements.add(
    LockElement(
      type: type,
      instanceId: instanceId,
      dx: dx,
      dy: dy + shift,
      fontSize: size,
      fontWeight: weight,
      color: color,
      font: font ?? 'Roboto',
    ),
  );

  void label(
    String value,
    double dx,
    double dy,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w600,
    String? font,
  }) => elements.add(
    LockElement(
      type: ElementType.normalText1,
      instanceId: _id,
      text: value,
      dx: dx,
      dy: dy + shift,
      fontSize: size,
      fontWeight: weight,
      color: color,
      font: font ?? 'Roboto',
    ),
  );

  void icon(double dx, double dy, double scale) => elements.add(
    LockElement(
      type: ElementType.weatherIconClock,
      dx: dx,
      dy: dy + shift,
      scale: scale,
    ),
  );
}

/// Helper to build a Weather ClockSetPreset.
ClockSetPreset buildWeatherPreset({
  required String id,
  required String name,
  required String user,
  required Color background,
  required void Function(InfoSetBuilder b) design,
}) {
  final b = InfoSetBuilder('wx', 40);
  design(b);
  return ClockSetPreset(
    id: id,
    name: name,
    user: user,
    background: background,
    elements: b.elements,
  );
}

/// Helper to build a Battery ClockSetPreset.
ClockSetPreset buildBatteryPreset({
  required String id,
  required String name,
  required String user,
  required Color background,
  required void Function(InfoSetBuilder b) design,
}) {
  final b = InfoSetBuilder('bt', 140);
  design(b);
  return ClockSetPreset(
    id: id,
    name: name,
    user: user,
    background: background,
    elements: b.elements,
  );
}
