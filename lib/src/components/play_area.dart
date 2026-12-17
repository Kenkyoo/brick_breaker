import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';
import '../config.dart';

class PlayArea extends RectangleComponent with HasGameReference<BrickBreaker> {
  PlayArea()
    : super(
        paint: Paint()..color = AppColors.playArea,
        children: [RectangleHitbox()],
      );

  final _gridPaint = Paint()
    ..color = AppColors.grid
    ..strokeWidth = 2;

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();
    size = Vector2(game.width, game.height);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (var x = gridStep; x < size.x; x += gridStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), _gridPaint);
    }
    for (var y = gridStep; y < size.y; y += gridStep) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), _gridPaint);
    }
  }
}
