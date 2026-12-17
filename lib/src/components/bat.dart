import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';
import '../config.dart';

class Bat extends PositionComponent
    with DragCallbacks, HasGameReference<BrickBreaker> {
  Bat({
    required this.cornerRadius,
    required super.position,
    required super.size,
  }) : super(anchor: Anchor.center, children: [RectangleHitbox()]);

  final Radius cornerRadius;

  final _paint = Paint()
    ..color = AppColors.primary
    ..style = PaintingStyle.fill;

  final _glow = Paint()
    ..color = AppColors.primary.withValues(alpha: 0.5)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size.toSize(),
      cornerRadius,
    );
    canvas.drawRRect(rrect, _glow);
    canvas.drawRRect(rrect, _paint);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    position.x = (position.x + event.localDelta.x).clamp(
      width / 2,
      game.width - width / 2,
    );
  }

  void moveBy(double dx) {
    for (final effect in children.whereType<MoveToEffect>().toList()) {
      effect.removeFromParent();
    }
    add(
      MoveToEffect(
        Vector2(
          (position.x + dx).clamp(width / 2, game.width - width / 2),
          position.y,
        ),
        EffectController(duration: 0.1),
      ),
    );
  }
}
