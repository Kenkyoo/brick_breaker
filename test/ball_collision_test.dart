import 'package:brick_breaker/src/brick_breaker.dart';
import 'package:brick_breaker/src/components/components.dart';
import 'package:brick_breaker/src/config.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Ball bounces off top, left, right walls, bounces off Bat, and removes after delay at bottom',
    (tester) async {
      final game = BrickBreaker();
      await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final ball = game.world.children.whereType<Ball>().single;
      final bat = game.world.children.whereType<Bat>().single;

      expect(game.world.children.whereType<Brick>().length, 50);
      expect(bat.position.y, closeTo(game.height * 0.95, 0.001));

      // Move bat with left and right arrow keys.
      final initialBatX = bat.position.x;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
      expect(bat.position.x, lessThan(initialBatX));

      final afterLeftX = bat.position.x;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      expect(bat.position.x, greaterThan(afterLeftX));

      // Drag bat horizontally.
      final widgetCenter = tester.getCenter(
        find.byType(GameWidget<BrickBreaker>),
      );
      bat.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.dragFrom(widgetCenter, const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(bat.position.x, greaterThan(game.width / 2));

      // Restore bat to bottom position for ball collision checks.
      bat.position.setValues(game.width / 2, game.height * 0.95);
      await tester.pump(const Duration(milliseconds: 16));

      // Bounce off Bat right of center -> reverses Y and deflects X positively.
      ball.position.setValues(
        bat.position.x + bat.size.x * 0.25,
        bat.position.y - bat.size.y / 2 - ball.radius - 2,
      );
      ball.velocity.setValues(0, 200);
      await tester.pump(const Duration(milliseconds: 50));
      expect(ball.velocity.y, lessThan(0));
      expect(ball.velocity.x, greaterThan(0));

      // Clear active collision state.
      ball.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));

      // Bounce off Bat left of center -> reverses Y and deflects X negatively.
      ball.position.setValues(
        bat.position.x - bat.size.x * 0.25,
        bat.position.y - bat.size.y / 2 - ball.radius - 2,
      );
      ball.velocity.setValues(0, 200);
      await tester.pump(const Duration(milliseconds: 50));
      expect(ball.velocity.y, lessThan(0));
      expect(ball.velocity.x, lessThan(0));

      // Clear active collision state.
      ball.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));

      // Bounce off top wall.
      ball.position.setValues(game.width / 2, ball.radius + 5);
      ball.velocity.setValues(0, -200);
      await tester.pump(const Duration(milliseconds: 50));
      expect(ball.velocity.y, greaterThan(0));
      expect(ball.isMounted, isTrue);

      // Clear active collision state.
      ball.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));

      // Bounce off left wall.
      ball.position.setValues(ball.radius + 5, game.height / 2);
      ball.velocity.setValues(-200, 0);
      await tester.pump(const Duration(milliseconds: 50));
      expect(ball.velocity.x, greaterThan(0));
      expect(ball.isMounted, isTrue);

      // Clear active collision state.
      ball.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));

      // Bounce off right wall.
      ball.position.setValues(game.width - ball.radius - 5, game.height / 2);
      ball.velocity.setValues(200, 0);
      await tester.pump(const Duration(milliseconds: 50));
      expect(ball.velocity.x, lessThan(0));
      expect(ball.isMounted, isTrue);

      // Clear active collision state.
      ball.position.setValues(game.width / 2, game.height / 2);
      await tester.pump(const Duration(milliseconds: 16));

      // Hit bottom edge -> ball stays mounted briefly, then removed after 0.35s delay.
      ball.position.setValues(game.width / 2, game.height - ball.radius - 5);
      ball.velocity.setValues(0, 200);
      await tester.pump(const Duration(milliseconds: 50));
      expect(game.world.children.whereType<Ball>(), isNotEmpty);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 16));
      expect(game.world.children.whereType<Ball>(), isEmpty);
    },
  );

  testWidgets(
    'Ball breaks bricks, reflects off hit side, speeds up, and removes Ball and Bat on last brick',
    (tester) async {
      final game = BrickBreaker();
      await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final ball = game.world.children.whereType<Ball>().single;
      final bricks = game.world.children.whereType<Brick>().toList();
      expect(bricks.length, 50);

      // Hit bottom of a bottom-row brick -> reflects Y downward and scales by difficultyModifier.
      final bottomRowBrick = bricks[4];
      ball.position.setValues(
        bottomRowBrick.position.x,
        bottomRowBrick.position.y +
            bottomRowBrick.size.y / 2 +
            ball.radius +
            2,
      );
      ball.velocity.setValues(100, -200);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 16));

      expect(bottomRowBrick.isMounted, isFalse);
      expect(ball.velocity.x, closeTo(100 * difficultyModifier, 0.01));
      expect(ball.velocity.y, closeTo(200 * difficultyModifier, 0.01));
      expect(game.world.children.whereType<Brick>().length, 49);

      // Remove all but one remaining brick, then hit the last brick.
      final remaining = game.world.children.whereType<Brick>().toList();
      final lastBrick = remaining.last;
      game.world.removeAll(remaining.sublist(0, remaining.length - 1));
      await tester.pump(const Duration(milliseconds: 16));
      expect(game.world.children.whereType<Brick>().length, 1);

      // Hit left side of lastBrick -> reflects X and removes Ball and Bat.
      ball.position.setValues(
        lastBrick.position.x - lastBrick.size.x / 2 - ball.radius - 2,
        lastBrick.position.y,
      );
      ball.velocity.setValues(200, 0);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 16));

      expect(ball.velocity.x, closeTo(-200 * difficultyModifier, 0.01));
      expect(game.world.children.whereType<Brick>(), isEmpty);
      expect(game.world.children.whereType<Ball>(), isEmpty);
      expect(game.world.children.whereType<Bat>(), isEmpty);
    },
  );
}
