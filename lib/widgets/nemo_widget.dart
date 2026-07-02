import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NemoWidget extends StatefulWidget {
  final double size;
  final bool animated;

  const NemoWidget({super.key, this.size = 80, this.animated = true});

  @override
  State<NemoWidget> createState() => _NemoWidgetState();
}

class _NemoWidgetState extends State<NemoWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bobAnimation;
  late Animation<double> _tailAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _bobAnimation = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _tailAnimation = Tween<double>(begin: -0.15, end: 0.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.animated) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, widget.animated ? _bobAnimation.value : 0),
          child: SizedBox(
            width: s,
            height: s * 0.7,
            child: CustomPaint(
              painter: _NemoPainter(tailAngle: _tailAnimation.value),
            ),
          ),
        );
      },
    );
  }
}

class _NemoPainter extends CustomPainter {
  final double tailAngle;
  _NemoPainter({this.tailAngle = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Body
    final bodyPaint = Paint()..color = AppColors.nemoOrange;
    final bodyPath = Path()
      ..addOval(Rect.fromCenter(
        center: Offset(w * 0.55, h * 0.5),
        width: w * 0.65,
        height: h * 0.75,
      ));
    canvas.drawPath(bodyPath, bodyPaint);

    // White stripes
    final stripePaint = Paint()..color = AppColors.nemoWhite;
    // Stripe 1
    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w * 0.55, h * 0.5), width: w * 0.08, height: h),
        stripePaint);
    // Stripe 2
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w * 0.7, h * 0.5), width: w * 0.06, height: h),
        stripePaint);
    // Stripe borders
    final borderPaint = Paint()
      ..color = Colors.black26
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(
        Rect.fromCenter(center: Offset(w * 0.55, h * 0.5), width: w * 0.08, height: h),
        borderPaint);
    canvas.restore();

    // Tail
    canvas.save();
    canvas.translate(w * 0.22, h * 0.5);
    canvas.rotate(tailAngle);
    final tailPaint = Paint()..color = AppColors.nemoOrange;
    final tailPath = Path()
      ..moveTo(0, 0)
      ..lineTo(-w * 0.22, -h * 0.35)
      ..lineTo(-w * 0.22, h * 0.35)
      ..close();
    canvas.drawPath(tailPath, tailPaint);
    canvas.restore();

    // Eye
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.8, h * 0.35), w * 0.08, eyePaint);
    final pupilPaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(w * 0.82, h * 0.35), w * 0.04, pupilPaint);
    // Eye shine
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.84, h * 0.32), w * 0.02, shinePaint);

    // Mouth (smile)
    final mouthPaint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.87, h * 0.52), width: w * 0.1, height: w * 0.08),
      0,
      math.pi,
      false,
      mouthPaint,
    );

    // Fin
    final finPaint = Paint()..color = AppColors.nemoOrange.withOpacity(0.85);
    final finPath = Path()
      ..moveTo(w * 0.6, h * 0.25)
      ..quadraticBezierTo(w * 0.7, 0, w * 0.75, h * 0.2)
      ..lineTo(w * 0.65, h * 0.3)
      ..close();
    canvas.drawPath(finPath, finPaint);
  }

  @override
  bool shouldRepaint(_NemoPainter oldDelegate) =>
      oldDelegate.tailAngle != tailAngle;
}
