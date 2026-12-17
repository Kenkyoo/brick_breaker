import 'package:brick_breaker/src/brick_breaker.dart';
import 'package:brick_breaker/src/components/components.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Ball bounces off top, left, right walls and is removed at bottom', (
    tester,
  ) async {
    final game = BrickBreaker();
    await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
    await tester.pump();
    await game.ready();

    final ball = game.world.children.whereType<Ball>().single;

    // Bounce off top wall.
    ball.position.setValues(game.width / 2, ball.radius + 5);
    ball.velocity.setValues(0, -200);
    game.update(0.05);
    expect(ball.velocity.y, greaterThan(0));
    expect(ball.isMounted, isTrue);

    // Move away from walls to clear active collision state.
    ball.position.setValues(game.width / 2, game.height / 2);
    game.update(0.01);

    // Bounce off left wall.
    ball.position.setValues(ball.radius + 5, game.height / 2);
    ball.velocity.setValues(-200, 0);
    game.update(0.05);
    expect(ball.velocity.x, greaterThan(0));
    expect(ball.isMounted, isTrue);

    // Clear active collision state.
    ball.position.setValues(game.width / 2, game.height / 2);
    game.update(0.01);

    // Bounce off right wall.
    ball.position.setValues(game.width - ball.radius - 5, game.height / 2);
    ball.velocity.setValues(200, 0);
    game.update(0.05);
    expect(ball.velocity.x, lessThan(0));
    expect(ball.isMounted, isTrue);

    // Clear active collision state.
    ball.position.setValues(game.width / 2, game.height / 2);
    game.update(0.01);

    // Hit bottom edge -> ball is removed.
    ball.position.setValues(game.width / 2, game.height - ball.radius - 5);
    ball.velocity.setValues(0, 200);
    game.update(0.05);
    game.update(0.01);
    expect(game.world.children.whereType<Ball>(), isEmpty);
  });
}
