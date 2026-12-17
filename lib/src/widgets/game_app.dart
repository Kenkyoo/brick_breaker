import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../brick_breaker.dart';
import '../config.dart';
import '../theme.dart';
import 'overlay_screen.dart';
import 'score_card.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key});

  @override
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final BrickBreaker game;

  @override
  void initState() {
    super.initState();
    game = BrickBreaker();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brick Breaker',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.backgroundTop, AppColors.background],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final padding = constraints.maxWidth < 600 ? 12.0 : 24.0;
                return Padding(
                  padding: EdgeInsets.all(padding),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        children: [
                          ScoreCard(score: game.score),
                          Expanded(
                            child: FittedBox(
                              child: _GameFrame(
                                child: GameWidget<BrickBreaker>(
                                  game: game,
                                  overlayBuilderMap: {
                                    PlayState.welcome.name: (context, game) =>
                                        const OverlayScreen(
                                          title: 'TAP TO PLAY',
                                          subtitle: 'Use arrow keys or swipe',
                                        ),
                                    PlayState.gameOver.name: (context, game) =>
                                        const OverlayScreen(
                                          title: 'G A M E   O V E R',
                                          subtitle: 'Tap to Play Again',
                                        ),
                                    PlayState.won.name: (context, game) =>
                                        const OverlayScreen(
                                          title: 'Y O U   W O N ! ! !',
                                          subtitle: 'Tap to Play Again',
                                        ),
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Marco redondeado con brillo. Mantiene el tamaño exacto del juego
/// (el borde se dibuja encima para no alterar las coordenadas).
class _GameFrame extends StatelessWidget {
  const _GameFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: gameWidth,
      height: gameHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 60,
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.6),
          width: 6,
        ),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(40), child: child),
    );
  }
}
