# Brick Breaker

Juego arcade 2D estilo Breakout hecho con **Flutter** y el motor **Flame**, basado en un codelab de Flutter y con un diseño visual propio (tema oscuro con neones). Rompé los 50 ladrillos con la bola sin dejarla caer.

🎮 Demo: https://kenkyoo.github.io/brick_breaker/

## Cómo se juega

- **Iniciar / reiniciar:** tocá la pantalla, o presioná `Espacio` o `Enter`.
- **Mover la paleta:** arrastrá con el dedo/mouse, o usá las flechas `←` y `→`.
- Cada ladrillo roto suma 1 punto y la bola acelera un 3 % con cada impacto.
- Ganás al romper todos los ladrillos; perdés si la bola toca el borde inferior.

## Tecnologías

- Flutter (SDK Dart `^3.14.0`)
- [`flame`](https://pub.dev/packages/flame) `^1.38.2`: bucle de juego, componentes y colisiones
- [`flutter_animate`](https://pub.dev/packages/flutter_animate) `^4.5.2`: animaciones de las pantallas superpuestas
- [`google_fonts`](https://pub.dev/packages/google_fonts) `^9.0.0`: Orbitron y Space Grotesk
- `material_ui` `^1.14.0`

## Estructura del proyecto

```
lib/
├── main.dart                  # Punto de entrada: ejecuta GameApp
└── src/
    ├── brick_breaker.dart     # Juego (FlameGame): estados, entrada de teclado y toques
    ├── config.dart            # Constantes del juego y paleta de colores (AppColors)
    ├── theme.dart             # ThemeData: colores y tipografías
    ├── components/            # Componentes Flame
    │   ├── ball.dart          #   Bola y su lógica de rebote
    │   ├── bat.dart           #   Paleta controlada por arrastre/teclado
    │   ├── brick.dart         #   Ladrillos
    │   ├── play_area.dart     #   Área de juego y paredes
    │   └── components.dart    #   Exporta los componentes
    └── widgets/               # Interfaz Flutter
        ├── game_app.dart      #   MaterialApp, layout responsive y marco del juego
        ├── score_card.dart    #   Marcador
        └── overlay_screen.dart#   Pantallas de inicio, game over y victoria
test/
└── ball_collision_test.dart   # Tests de flujo del juego y colisiones
```

> Este proyecto no tiene un `data.dart`: los datos y constantes están en `lib/src/config.dart`, y la presentación en `lib/src/widgets/` y `lib/src/theme.dart`.

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible con `pubspec.yaml` (Flutter `>=3.47.0`, Dart `^3.14.0`)
- Un dispositivo, emulador o navegador para ejecutarlo

## Ejecutar en local

```bash
git clone https://github.com/Kenkyoo/brick_breaker.git
cd brick_breaker
flutter pub get
flutter run
```

Para elegir plataforma, por ejemplo en el navegador: `flutter run -d chrome`.

## Tests

```bash
flutter test
```

## Compilar la versión web

```bash
flutter build web --release --base-href "/brick_breaker/"
```

El resultado queda en `build/web`. Reemplazá `brick_breaker` por el nombre de tu repositorio si lo cambiaste.

## Despliegue en GitHub Pages

El workflow `.github/workflows/deploy.yml` compila la app y la publica en GitHub Pages en cada push a `main` o `master`. Para activarlo, en **Settings > Pages** del repositorio elegí **Source: GitHub Actions**.

## Estado actual y posibles mejoras

Implementado: un nivel con 50 ladrillos, puntaje, pantallas de inicio, game over y victoria, y controles táctiles y de teclado.

Todavía no incluye (ideas a futuro): puntaje máximo persistente, sonido, múltiples niveles ni power-ups.

## Créditos

Basado en el codelab de Flutter para crear un juego con Flame.
