import 'package:flutter/material.dart';

/// Vertical animated gauge for HP / Sanity display.
///
/// TODO: Rive integration — replace [CustomPaint] below with:
///   RiveAnimation.asset(
///     'assets/animations/gauge.riv',
///     onInit: (artboard) {
///       final ctrl = StateMachineController.fromArtboard(artboard, 'GaugeMachine');
///       ctrl?.findInput<double>('fillRatio')?.value = fillRatio;
///       artboard.addController(ctrl!);
///     },
///   )
class AnimatedGauge extends StatefulWidget {
  final String label;
  final int currentValue;
  final int maxValue;
  final Color primaryColor;
  final Color secondaryColor;

  const AnimatedGauge({
    super.key,
    required this.label,
    required this.currentValue,
    required this.maxValue,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  State<AnimatedGauge> createState() => _AnimatedGaugeState();
}

class _AnimatedGaugeState extends State<AnimatedGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fillAnim;

  double get _targetRatio => widget.maxValue > 0
      ? (widget.currentValue / widget.maxValue).clamp(0.0, 1.0)
      : 0.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fillAnim = Tween<double>(begin: 0, end: _targetRatio).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(AnimatedGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldRatio = oldWidget.maxValue > 0
        ? (oldWidget.currentValue / oldWidget.maxValue).clamp(0.0, 1.0)
        : 0.0;
    if (oldRatio != _targetRatio) {
      final from = _fillAnim.value;
      _fillAnim = Tween<double>(begin: from, end: _targetRatio).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
      );
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: widget.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: AnimatedBuilder(
              animation: _fillAnim,
              builder: (context, _) => CustomPaint(
                painter: _GaugePainter(
                  fillRatio: _fillAnim.value,
                  primaryColor: widget.primaryColor,
                  secondaryColor: widget.secondaryColor,
                  isDark: isDark,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.currentValue}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: widget.primaryColor,
            ),
          ),
          Text(
            '/${widget.maxValue}',
            style: TextStyle(
              fontSize: 9,
              color: widget.primaryColor.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double fillRatio;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isDark;

  _GaugePainter({
    required this.fillRatio,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(6);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // Background track
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = isDark
            ? primaryColor.withValues(alpha: 0.12)
            : primaryColor.withValues(alpha: 0.08),
    );

    // Filled portion (grows from bottom)
    if (fillRatio > 0.005) {
      final fillH = size.height * fillRatio;
      final fillTop = size.height - fillH;
      final fillRect = Rect.fromLTWH(0, fillTop, size.width, fillH);

      canvas.drawRRect(
        RRect.fromRectAndRadius(fillRect, radius),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryColor.withValues(alpha: 0.85),
              secondaryColor,
            ],
          ).createShader(fillRect),
      );

      // Glow line at the liquid surface
      canvas.drawLine(
        Offset(2, fillTop + 1.5),
        Offset(size.width - 2, fillTop + 1.5),
        Paint()
          ..color = primaryColor.withValues(alpha: 0.9)
          ..strokeWidth = 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Tick marks (4 lines → 5 equal segments)
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 0.8;
    for (int i = 1; i <= 4; i++) {
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), tickPaint);
    }

    // Border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fillRatio != fillRatio || old.primaryColor != primaryColor;
}
