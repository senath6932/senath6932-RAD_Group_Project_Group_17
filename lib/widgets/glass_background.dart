import 'package:flutter/material.dart';

class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          'assets/loadscreen.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
        ),
        Container(
          color: Colors.black.withValues(alpha: 0.50),
        ),
        Container(
          color: const Color(0xFF08242A).withValues(alpha: 0.18),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
