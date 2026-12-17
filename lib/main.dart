import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'src/brick_breaker.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final BrickBreaker _game;

  @override
  void initState() {
    super.initState();
    _game = BrickBreaker();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Scaffold(body: GameWidget(game: _game)));
  }
}
