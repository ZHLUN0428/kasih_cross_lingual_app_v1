import 'package:flutter/material.dart';

class AnimatedBorder extends StatefulWidget {
  final Widget child;
  final bool isPulsating; // Controls whether the border should pulsate

  const AnimatedBorder({
    Key? key,
    required this.child,
    this.isPulsating = true,
  }) : super(key: key);

  @override
  _AnimatedBorderState createState() => _AnimatedBorderState();
}

class _AnimatedBorderState extends State<AnimatedBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1), // Duration of one pulsate cycle
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isPulsating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsating && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPulsating && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPulsating) {
      return AnimatedBuilder(
        animation: _opacityAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _PulsatingBlueBorderPainter(_opacityAnimation.value),
            child: widget.child,
          );
        },
      );
    } else {
      return widget.child; // No border when not pulsating
    }
  }
}

class _PulsatingBlueBorderPainter extends CustomPainter {
  final double opacity;

  _PulsatingBlueBorderPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final double borderWidth = 3.0; // Thickness of the border

    final Paint paint = Paint()
      ..color = Colors.lightBlue.withOpacity(opacity) // Lighter blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final RRect rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(_PulsatingBlueBorderPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
