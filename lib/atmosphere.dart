// ignore: deprecated_member_use
import 'package:flutter/material.dart';

enum MapScene {
  greenwich('assets/scene/greenwich.webp'),
  park('assets/scene/central_park.webp'),
  courtyard('assets/scene/courtyard.webp');

  final String path;
  const MapScene(this.path);
}

/// Original map screenshots, with dark scrims so all text stays readable.
class Atmosphere extends StatelessWidget {
  final Widget child;
  final MapScene scene;
  const Atmosphere({
    super.key,
    required this.child,
    this.scene = MapScene.greenwich,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 740;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: Stack(fit: StackFit.expand, children: [
                const ColoredBox(color: Color(0xff171b17)),
                Image.asset(
                  scene.path,
                  fit: BoxFit.cover,
                  alignment: scene == MapScene.park
                      ? const Alignment(.12, -.15)
                      : Alignment.center,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                ),
                // The original details and lighting are left intact; only the
                // UI applies a green-black veil and a soft central scrim.
                ColoredBox(
                    color: wide
                        ? const Color(0x99101513)
                        : const Color(0xb5101513)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: wide
                          ? const [
                              Color(0x00101513),
                              Color(0x58101513),
                              Color(0x58101513),
                              Color(0x00101513)
                            ]
                          : const [Color(0x19101513), Color(0x20101513)],
                      stops: wide ? const [0, .30, .70, 1] : null,
                    ),
                  ),
                ),
                const DecoratedBox(
                    decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x2a101513),
                        Color(0x00101513),
                        Color(0x40101513)
                      ]),
                )),
              ]),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
