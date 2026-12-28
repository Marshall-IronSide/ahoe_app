import 'package:flutter/material.dart';

/// Ahoé logo: two-tone heart with three people heads (same drawing as the mockup).
class AhoeMark extends StatelessWidget {
  const AhoeMark({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _MarkPainter());
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    final green = Paint()..color = const Color(0xFF12A150);
    final yellow = Paint()..color = const Color(0xFFFFCE00);
    final left = Path()
      ..moveTo(24, 45)
      ..cubicTo(8, 34, 3, 26, 4, 19)
      ..cubicTo(5, 10, 17, 8, 24, 17)
      ..close();
    final right = Path()
      ..moveTo(24, 45)
      ..cubicTo(40, 34, 45, 26, 44, 19)
      ..cubicTo(43, 10, 31, 8, 24, 17)
      ..close();
    canvas.drawPath(left, green);
    canvas.drawPath(right, yellow);
    canvas.drawCircle(const Offset(17, 7), 5, yellow);
    canvas.drawCircle(const Offset(31, 7), 5, green);
    canvas.drawCircle(const Offset(24, 25), 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Independence Monument of Lomé with a palm tree.
class Monument extends StatelessWidget {
  const Monument({super.key, this.width = 100});
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, width * 0.75), painter: _MonumentPainter());
}

class _MonumentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 90);
    final stone = Paint()..color = const Color(0xFFD9C9A8);
    canvas.drawRect(const Rect.fromLTWH(30, 20, 60, 12), stone);
    canvas.drawRect(const Rect.fromLTWH(36, 32, 14, 52), stone);
    canvas.drawRect(const Rect.fromLTWH(70, 32, 14, 52), stone);
    canvas.drawRect(const Rect.fromLTWH(26, 84, 68, 6), stone);

    final star = Path()
      ..moveTo(60, 3)
      ..lineTo(63, 12)
      ..lineTo(72, 12)
      ..lineTo(65, 17)
      ..lineTo(68, 26)
      ..lineTo(60, 20)
      ..lineTo(52, 26)
      ..lineTo(55, 17)
      ..lineTo(48, 12)
      ..lineTo(57, 12)
      ..close();
    canvas.drawPath(star, Paint()..color = Colors.white);

    final palm = Paint()
      ..color = const Color(0xFF1D7A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final trunk = Path()
      ..moveTo(106, 90)
      ..lineTo(106, 52)
      ..moveTo(106, 52)
      ..quadraticBezierTo(96, 43, 91, 54)
      ..moveTo(106, 52)
      ..quadraticBezierTo(114, 41, 120, 53)
      ..moveTo(106, 52)
      ..quadraticBezierTo(104, 39, 94, 40);
    canvas.drawPath(trunk, palm);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Yellow and green wave at the bottom of the blue header.
class HeroWave extends StatelessWidget {
  const HeroWave({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: 40, width: double.infinity, child: CustomPaint(painter: _WavePainter()));
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 40);
    final yellow = Path()
      ..moveTo(0, 6)
      ..quadraticBezierTo(90, -6, 200, 24)
      ..quadraticBezierTo(310, 54, 360, 12)
      ..lineTo(360, 40)
      ..lineTo(0, 40)
      ..close();
    final green = Path()
      ..moveTo(190, 28)
      ..quadraticBezierTo(290, 38, 360, 10)
      ..lineTo(360, 40)
      ..lineTo(190, 40)
      ..close();
    final white = Path()
      ..moveTo(0, 14)
      ..quadraticBezierTo(100, 2, 200, 30)
      ..quadraticBezierTo(300, 58, 360, 22)
      ..lineTo(360, 40)
      ..lineTo(0, 40)
      ..close();
    canvas.drawPath(yellow, Paint()..color = const Color(0xFFF7B928));
    canvas.drawPath(green, Paint()..color = const Color(0xFF0B8A43));
    canvas.drawPath(white, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
