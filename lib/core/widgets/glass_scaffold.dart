import 'dart:ui';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Provides a liquid glass ambient light mesh gradient background scaffold.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.lightMeshGradient,
      ),
      child: Stack(
        children: [
          const _DriftingOrb(
            top: -80,
            left: -60,
            color: AppColors.primary,
            size: 320,
            driftRange: 20,
            duration: Duration(seconds: 7),
          ),
          _DriftingOrb(
            top: 200,
            right: -80,
            color: Color.lerp(AppColors.primary, AppColors.skyBlue, 0.6)!,
            size: 360,
            driftRange: 40,
            duration: const Duration(seconds: 9),
          ),
          _DriftingOrb(
            bottom: -100,
            left: 20,
            color: Color.lerp(AppColors.primary, AppColors.background, 0.3)!,
            size: 380,
            driftRange: 10,
            duration: const Duration(seconds: 5),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            appBar: appBar,
            body: body,
            floatingActionButton: floatingActionButton,
            floatingActionButtonLocation: const CustomFabLocation(),
          ),
        ],
      ),
    );
  }
}

class CustomFabLocation extends FloatingActionButtonLocation {
  const CustomFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double fabX = scaffoldGeometry.scaffoldSize.width - 200;
    final double fabY = scaffoldGeometry.scaffoldSize.height - 750;
    return Offset(fabX, fabY);
  }
}

/// Wraps an [_AmbientOrb] in a [Positioned] whose offset drifts gently
/// back and forth over time, giving the ambient background subtle life.
class _DriftingOrb extends StatefulWidget {
  const _DriftingOrb({
    required this.color,
    required this.size,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.driftRange = 50,
    this.duration = const Duration(seconds: 1),
  });

  final Color color;
  final double size;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double driftRange;
  final Duration duration;

  @override
  State<_DriftingOrb> createState() => _DriftingOrbState();
}

class _DriftingOrbState extends State<_DriftingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _offset = Tween<Offset>(
      begin: Offset(-widget.driftRange, -widget.driftRange * 0.6),
      end: Offset(widget.driftRange, widget.driftRange * 0.6),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) {
        return Positioned(
          top: widget.top == null ? null : widget.top! + _offset.value.dy,
          bottom:
              widget.bottom == null ? null : widget.bottom! - _offset.value.dy,
          left: widget.left == null ? null : widget.left! + _offset.value.dx,
          right: widget.right == null ? null : widget.right! - _offset.value.dx,
          child: child ?? const SizedBox.shrink(),
        );
      },
      child: _AmbientOrb(
        color: widget.color,
        size: widget.size,
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;
  static const double _sigma = 15;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: _sigma,
        sigmaY: _sigma,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.65),
              color.withValues(alpha: 0.4),
              color.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}
