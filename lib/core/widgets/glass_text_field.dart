import 'dart:ui';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Text input field formatted in a frosted liquid glass wrapper.
///
/// The [labelText] stays fully visible while the field holds focus; it never
/// collapses out of view during the floating-label animation.
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    required this.controller,
    required this.labelText,
    super.key,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
  });

  final TextEditingController controller;

  /// Optional focus node controlling the field. When omitted, an internal
  /// node is created and disposed together with this widget.
  final FocusNode? focusNode;

  final String labelText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: TextFormField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          obscureText: widget.obscureText,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: widget.labelText,
            // Always float the label so it remains visible when the field is
            // focused instead of animating away over the blurred backdrop.
            floatingLabelBehavior: FloatingLabelBehavior.always,
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.suffixIcon,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.55),
            labelStyle: const TextStyle(
              color: AppColors.textSecondary,
            ),
            floatingLabelStyle: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
