import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';
import '../config.dart';
import 'ball.dart';
import 'bat.dart';

class Brick extends RectangleComponent
    with CollisionCallbacks, HasGameReference<BrickBreaker> {
  Brick({required super.position, required Color color})
    : super(
        size: Vector2(brickWidth, brickHeight),
        anchor: Anchor.center,
        paint: Paint()
          ..color = color
          ..style = PaintingStyle.fill,
        children: [RectangleHitbox()],
      );

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size.toSize(),
        const Radius.circular(10),
      ),
      paint,
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Ball && !isRemoving) {
      removeFromParent();
      game.score.value++;

      final remainingBricks = game.world.children.whereType<Brick>().where(
        (brick) => brick != this && !brick.isRemoving,
      );
      if (remainingBricks.isEmpty) {
        game.playState = PlayState.won;
        game.world.removeAll(game.world.children.whereType<Ball>().toList());
        game.world.removeAll(game.world.children.whereType<Bat>().toList());
      }
    }
  }
}
