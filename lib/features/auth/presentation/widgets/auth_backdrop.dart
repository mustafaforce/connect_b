import 'package:connect_b/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE9F5EC), Color(0xFFF6FAF8), Color(0xFFF2F4FA)],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -100,
          left: -80,
          child: _blob(
            size: 260,
            color: AppColors.primaryGreen.withValues(alpha: 0.14),
          ),
        ),
        Positioned(
          top: 120,
          right: -110,
          child: _blob(
            size: 300,
            color: AppColors.deepBlue.withValues(alpha: 0.1),
          ),
        ),
        Positioned(
          bottom: -120,
          left: 40,
          child: _blob(
            size: 260,
            color: AppColors.actionGreen.withValues(alpha: 0.12),
          ),
        ),
        child,
      ],
    );
  }

  Widget _blob({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
