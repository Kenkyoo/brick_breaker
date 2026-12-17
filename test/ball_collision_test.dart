import 'package:brick_breaker/src/brick_breaker.dart';
import 'package:brick_breaker/src/components/components.dart';
import 'package:brick_breaker/src/config.dart';
import 'package:brick_breaker/src/widgets/game_app.dart';
import 'package:brick_breaker/src/widgets/overlay_screen.dart';
import 'package:brick_breaker/src/widgets/score_card.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'GameApp starts in welcome, starts on tap/Space/Enter, and shows gameOver and won overlays',
    (tester) async {
      await tester.pumpWidget(const GameApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(find.byType(ScoreCard), findsOneWidget);
      expect(find.text('SCORE: 0'), findsOneWidget);
      expect(find.byType(OverlayScreen), findsOneWidget);
      expect(find.text('TAP TO PLAY'), findsOneWidget);
      expect(find.text('Use arrow keys or swipe'), findsOneWidget);
      final gameWidget = tester.widget<GameWidget<BrickBreaker>>(
        find.byType(GameWidget<BrickBreaker>),
      );
      final game = gameWidget.game!;
      expect(game.debugMode, isFalse);
      expect(game.playState, PlayState.welcome);
      expect(game.world.children.whereType<Ball>(), isEmpty);
      expect(game.world.children.whereType<Bat>(), isEmpty);
      expect(game.world.children.whereType<Brick>(), isEmpty);

      // Tap screen to start game.
      await tester.tap(find.byType(GameWidget<BrickBreaker>));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(game.playState, PlayState.playing);
      expect(find.text('TAP TO PLAY'), findsNothing);
      expect(game.world.children.whereType<Ball>().length, 1);
      expect(game.world.children.whereType<Bat>().length, 1);
      expect(game.world.children.whereType<Brick>().length, 50);

      // Break one brick -> score increments to 1 and ScoreCard updates.
      final firstTestBrick = game.world.children.whereType<Brick>().elementAt(4);
      final testBall = game.world.children.whereType<Ball>().single;
      testBall.position.setValues(
        firstTestBrick.position.x,
        firstTestBrick.position.y +
            firstTestBrick.size.y / 2 +
            testBall.radius +
            2,
      );
      testBall.velocity.setValues(0, -200);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 16));
      expect(game.score.value, 1);
      expect(find.text('SCORE: 1'), findsOneWidget);

      // Hit bottom edge -> transitions to gameOver after 0.35s delay.
      final ball = game.world.children.whereType<Ball>().single;
      ball.position.setValues(game.width / 2, game.height - ball.radius - 5);
      ball.velocity.setValues(0, 200);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 16));

      expect(game.playState, PlayState.gameOver);
      expect(find.text('G A M E   O V E R'), findsOneWidget);
      expect(find.text('Tap to Play Again'), findsOneWidget);

      // Press Space to restart -> score resets to 0.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);

      expect(game.playState, PlayState.playing);
      expect(game.score.value, 0);
      expect(find.text('SCORE: 0'), findsOneWidget);
      expect(find.text('G A M E   O V E R'), findsNothing);
      expect(game.world.children.whereType<Brick>().length, 50);

      // Break last brick -> transitions to won.
      final bricks = game.world.children.whereType<Brick>().toList();
      final lastBrick = bricks.last;
      game.world.removeAll(bricks.sublist(0, bricks.length - 1));
      await tester.pump(const Duration(milliseconds: 16));

      final ball2 = game.world.children.whereType<Ball>().single;
      ball2.position.setValues(
        lastBrick.position.x - lastBrick.size.x / 2 - ball2.radius - 2,
        lastBrick.position.y,
      );
      ball2.velocity.setValues(200, 0);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 16));

      expect(game.playState, PlayState.won);
      expect(find.text('Y O U   W O N ! ! !'), findsOneWidget);
      expect(game.world.children.whereType<Ball>(), isEmpty);
      expect(game.world.children.whereType<Bat>(), isEmpty);

      // Press Enter to restart from won state.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

      expect(game.playState, PlayState.playing);
      expect(find.text('Y O U   W O N ! ! !'), findsNothing);
      expect(game.world.children.whereType<Brick>().length, 50);
    },
  );

  testWidgets(
    'Ball bounces off top, left, right walls, bounces off Bat, and breaks bricks with speedup',
    (tester) async {
      final game = BrickBreaker();
      await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      game.startGame();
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

      // Hit bottom of a bottom-row brick -> reflects Y downward and scales by difficultyModifier.
      final bottomRowBrick = game.world.children.whereType<Brick>().elementAt(4);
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
    },
  );
}
