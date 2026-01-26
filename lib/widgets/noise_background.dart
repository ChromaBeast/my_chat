import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NoiseBackground extends StatelessWidget {
  final Widget child;
  final double opacity;

  const NoiseBackground({super.key, required this.child, this.opacity = 0.07});

  static const String _noiseSvg = '''
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <filter id="noise">
    <feTurbulence type="fractalNoise" baseFrequency="0.8" numOctaves="3" stitchTiles="stitch"/>
  </filter>
  <rect width="100%" height="100%" filter="url(#noise)" opacity="1"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Solid black background
        Container(color: Colors.black),
        // Noise Overlay
        Positioned.fill(
          child: Opacity(
            opacity: opacity,
            child: SvgPicture.string(
              _noiseSvg,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
        // Content
        child,
      ],
    );
  }
}
