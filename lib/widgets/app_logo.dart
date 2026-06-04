import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class AppLogoFull extends StatelessWidget {
  final double size;

  const AppLogoFull({super.key, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/logo.png',
          width: size * 0.55,
          height: size * 0.55,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'SAVE',
                style: TextStyle(
                  color: const Color(0xFF00C853),
                  fontSize: size * 0.085,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              TextSpan(
                text: 'YOURBETS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.085 * 0.82,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
