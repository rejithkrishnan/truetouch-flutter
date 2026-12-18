import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

/// Toddler-safe Home button that requires a continuous hold (default 2 seconds)
/// with a visible progress ring and rhythmic haptic pulses before navigating
/// back to the Home Hub.
class HoldToHomeButton extends StatefulWidget {
  final Color iconColor;
  final double iconSize;
  final Duration holdDuration;
  final bool glassmorphic;
  final VoidCallback? onCompleted;

  const HoldToHomeButton({
    super.key,
    this.iconColor = AppColors.titleText,
    this.iconSize = 36.0,
    this.holdDuration = const Duration(milliseconds: 2000),
    this.glassmorphic = false,
    this.onCompleted,
  });

  @override
  State<HoldToHomeButton> createState() => _HoldToHomeButtonState();
}

class _HoldToHomeButtonState extends State<HoldToHomeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _hapticTimer;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _stopHaptics();
        HapticFeedback.mediumImpact();
        _isHolding = false;
        _controller.reset();
        if (!mounted) return;
        if (widget.onCompleted != null) {
          widget.onCompleted!();
        } else {
          context.pop();
        }
      }
    });
  }

  @override
  void dispose() {
    _stopHaptics();
    _controller.dispose();
    super.dispose();
  }

  void _startHold() {
    if (_isHolding) return;
    _isHolding = true;
    HapticFeedback.selectionClick();
    _hapticTimer?.cancel();
    _hapticTimer = Timer.periodic(const Duration(milliseconds: 140), (_) {
      if (_isHolding) {
        HapticFeedback.selectionClick();
      }
    });
    _controller.forward();
    setState(() {});
  }

  void _cancelHold() {
    if (!_isHolding) return;
    _isHolding = false;
    _stopHaptics();
    _controller.reverse();
    setState(() {});
  }

  void _stopHaptics() {
    _hapticTimer?.cancel();
    _hapticTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final buttonSize = max(52.0, widget.iconSize + 18.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _startHold(),
      onTapUp: (_) => _cancelHold(),
      onTapCancel: _cancelHold,
      child: SizedBox(
        width: buttonSize + 12,
        height: buttonSize + 12,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                if (progress > 0.01)
                  SizedBox(
                    width: buttonSize + 8,
                    height: buttonSize + 8,
                    child: CustomPaint(
                      painter: _HoldRingPainter(
                        progress: progress,
                        color: widget.iconColor,
                      ),
                    ),
                  ),
                Container(
                  width: buttonSize,
                  height: buttonSize,
                  decoration: widget.glassmorphic
                      ? BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: _isHolding ? 0.28 : 0.15,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        )
                      : BoxDecoration(
                          color: _isHolding
                              ? widget.iconColor.withValues(alpha: 0.14)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                  child: Icon(
                    Icons.home_rounded,
                    size: widget.iconSize,
                    color: widget.iconColor,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HoldRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _HoldRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 2.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HoldRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
