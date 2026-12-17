import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';
import '../config.dart';
import 'bat.dart';
import 'brick.dart';
import 'play_area.dart';

class Ball extends CircleComponent
    with CollisionCallbacks, HasGameReference<BrickBreaker> {
  Ball({
    required this.velocity,
    required super.position,
    required double radius,
  }) : super(
         radius: radius,
         anchor: Anchor.center,
         paint: Paint()
           ..color = AppColors.ball
           ..style = PaintingStyle.fill,
         children: [CircleHitbox()],
       );

  final Vector2 velocity;

  final _glow = Paint()
    ..color = AppColors.ball.withValues(alpha: 0.45)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(Offset(radius, radius), radius * 1.6, _glow);
    super.render(canvas);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayArea) {
      if (intersectionPoints.any((point) => point.y <= 0)) {
        velocity.y = -velocity.y;
      }
      if (intersectionPoints.any(
        (point) => point.x <= 0 || point.x >= game.width,
      )) {
        velocity.x = -velocity.x;
      }
      if (intersectionPoints.any((point) => point.y >= game.height)) {
        add(
          RemoveEffect(
            delay: 0.35,
            onComplete: () {
              game.playState = PlayState.gameOver;
            },
          ),
        );
      }
    } else if (other is Bat) {
      velocity.y = -velocity.y;
      velocity.x =
          velocity.x +
          (position.x - other.position.x) / other.size.x * game.width * 0.3;
    } else if (other is Brick) {
      final distToSideX = (position.x - other.position.x).abs() - other.size.x / 2;
      final distToSideY = (position.y - other.position.y).abs() - other.size.y / 2;
      if ((distToSideX - distToSideY).abs() < 1e-6) {
        velocity.x = -velocity.x;
        velocity.y = -velocity.y;
      } else if (distToSideX > distToSideY) {
        velocity.x = -velocity.x;
      } else {
        velocity.y = -velocity.y;
      }
      velocity.scale(difficultyModifier);
    }
  }
}
