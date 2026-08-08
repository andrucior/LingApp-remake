import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Modern frosted liquid glass app bar with specular border and smart back button.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    required this.title,
    super.key,
    this.actions,
    this.leading,
    this.height = kToolbarHeight,
  });

  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    Widget? effectiveLeading = leading;

    if (effectiveLeading == null) {
      final String location = GoRouterState.of(context).matchedLocation;
      final bool isRootPage = location == '/home' || location == '/auth';
      final bool canPop = context.canPop();

      if (!isRootPage || canPop) {
        effectiveLeading = IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        );
      }
    }

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: effectiveLeading,
      title: title,
      actions: actions,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 18,
            sigmaY: 18,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0x8CFFFFFF),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.glassBorder,
                  width: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

