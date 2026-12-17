import 'dart:async';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';

class PlayArea extends RectangleComponent with HasGameReference<BrickBreaker> {
  PlayArea() : super(paint: Paint()..color = const Color(0xfff2e8cf));

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();
    size = Vector2(game.width, game.height);
  }
}
