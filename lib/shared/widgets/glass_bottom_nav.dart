import 'dart:ui';

import 'package:flutter/material.dart';

class GlassBottomNav extends StatelessWidget {
  final int currentIndex;

  final Function(int) onTap;

  const GlassBottomNav({
    super.key,

    required this.currentIndex,

    required this.onTap,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final isDark =
        theme.brightness ==
            Brightness.dark;

    final selectedColor = isDark
        ? Colors.white
            .withValues(
            alpha: 0.85,
          )
        : Colors.black
            .withValues(
            alpha: 0.65,
          );

    final unselectedColor =
        theme.colorScheme
            .onSurfaceVariant
            .withValues(
          alpha: 0.75,
        );

    final items = [
      (
        Icons.home_outlined,
        Icons.home,
        'Home',
      ),

      (
        Icons.calendar_month_outlined,
        Icons.calendar_month,
        'Calendar',
      ),

      (
        Icons.check_circle_outline,
        Icons.check_circle,
        'ToDo',
      ),

      (
        Icons.settings_outlined,
        Icons.settings,
        'Settings',
      ),
    ];

    return Container(
      margin:
          const EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: 20,
      ),

      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(32),

        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 24,
            sigmaY: 24,
          ),

          child: Container(
            height: 72,

            decoration:
                BoxDecoration(
              color: isDark
                  ? Colors.black
                      .withValues(
                      alpha: 0.35,
                    )
                  : Colors.white
                      .withValues(
                      alpha: 0.55,
                    ),

              borderRadius:
                  BorderRadius.circular(
                32,
              ),

              border: Border.all(
                color: isDark
                    ? Colors.white
                        .withValues(
                        alpha: 0.18,
                      )
                    : Colors.white
                        .withValues(
                        alpha: 0.75,
                      ),

                width: 1.2,
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withValues(
                    alpha: isDark
                        ? 0.25
                        : 0.10,
                  ),

                  blurRadius: 24,

                  offset:
                      const Offset(
                    0,
                    10,
                  ),
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceEvenly,

              children:
                  List.generate(
                items.length,
                (index) {
                  final selected =
                      index ==
                          currentIndex;

                  return Expanded(
                    child:
                        GestureDetector(
                      onTap: () =>
                          onTap(index),

                      behavior:
                          HitTestBehavior
                              .opaque,

                      child: Center(
                        child:
                            AnimatedContainer(
                          duration:
                              const Duration(
                            milliseconds:
                                250,
                          ),

                          curve:
                              Curves.easeOut,

                          width: selected
                              ? 52
                              : 44,

                          height: selected
                              ? 52
                              : 44,

                          decoration:
                              BoxDecoration(
                            color: selected
                                ? isDark
                                    ? Colors.white
                                        .withValues(
                                        alpha:
                                            0.12,
                                      )
                                    : Colors.black
                                        .withValues(
                                        alpha:
                                            0.06,
                                      )
                                : Colors
                                    .transparent,

                            shape:
                                BoxShape
                                    .circle,

                            border: selected
                                ? Border.all(
                                    color: isDark
                                        ? Colors.white
                                            .withValues(
                                            alpha:
                                                0.15,
                                          )
                                        : Colors.black
                                            .withValues(
                                            alpha:
                                                0.08,
                                          ),
                                  )
                                : null,
                          ),

                          child:
                              AnimatedScale(
                            scale: selected
                                ? 1.08
                                : 1.0,

                            duration:
                                const Duration(
                              milliseconds:
                                  250,
                            ),

                            child: Icon(
                              selected
                                  ? items[index]
                                      .$2
                                  : items[index]
                                      .$1,

                              size: 24,

                              color: selected
                                  ? selectedColor
                                  : unselectedColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
