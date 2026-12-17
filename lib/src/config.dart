import 'package:material_ui/material_ui.dart';

/// Paleta única del juego. Cualquier color de UI o de componentes sale de aquí.
class AppColors {
  AppColors._();

  static const background = Color(0xff0b1020);
  static const backgroundTop = Color(0xff1a1040);
  static const surface = Color(0xff151b38);
  static const playArea = Color(0xff0f1530);
  static const grid = Color(0x14ffffff);

  static const primary = Color(0xff22d3ee); // cian
  static const secondary = Color(0xfff472b6); // rosa
  static const accent = Color(0xfffbbf24); // ámbar
  static const ball = Color(0xfffef3c7);

  static const textPrimary = Color(0xffe8ecff);
  static const textMuted = Color(0xff9aa5d1);
}

const brickColors = [
  Color(0xfff472b6),
  Color(0xffe879f9),
  Color(0xffc084fc),
  Color(0xffa78bfa),
  Color(0xff818cf8),
  Color(0xff60a5fa),
  Color(0xff38bdf8),
  Color(0xff22d3ee),
  Color(0xff2dd4bf),
  Color(0xff4ade80),
];

const gameWidth = 820.0;
const gameHeight = 1600.0;
const ballRadius = gameWidth * 0.02;
const batWidth = gameWidth * 0.2;
const batHeight = ballRadius * 2;
const batStep = gameWidth * 0.05;
const brickGutter = gameWidth * 0.015;
final brickWidth =
    (gameWidth - (brickGutter * (brickColors.length + 1))) / brickColors.length;
const brickHeight = gameHeight * 0.03;
const difficultyModifier = 1.03;
const gridStep = gameWidth / 10;
