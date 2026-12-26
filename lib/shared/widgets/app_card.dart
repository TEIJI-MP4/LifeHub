import 'dart:ui';

import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark =
        theme.brightness == Brightness.dark;

    // ガラスの見た目はそのまま、再描画の範囲だけ絞る
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 18,
          sigmaY: 18,
        ),

        child: Container(
          width: double.infinity,
          padding: padding ??
              const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(
                    alpha: 0.34,
                  )
                : Colors.white.withValues(
                    alpha: 0.36,
                  ),

            borderRadius:
                BorderRadius.circular(20),

            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(
                      alpha: 0.28,
                    )
                  : Colors.white.withValues(
                      alpha: 0.55,
                    ),

              width: 1,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isDark ? 0.25 : 0.10,
                ),

                blurRadius: 18,

                offset: const Offset(
                  0,
                  6,
                ),
              ),
            ],
          ),

          child: child,
          ),
        ),
      ),
    );
  }
}
