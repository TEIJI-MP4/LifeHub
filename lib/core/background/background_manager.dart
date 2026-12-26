import 'dart:typed_data';

import 'package:flutter/material.dart';


enum BackgroundType {
  defaultBackground,
  gradient,
  photo,
}


class BackgroundManager {

  static Widget buildBackground(
    BuildContext context,
    BackgroundType type, {
    Uint8List? imageBytes,
  }) {

    switch (type) {

      case BackgroundType.photo:

        if (imageBytes != null) {

          return Image.memory(

            imageBytes,

            fit: BoxFit.cover,

            width: double.infinity,

            height: double.infinity,
          );
        }


        return _defaultBackground(
          context,
        );


      case BackgroundType.gradient:

        return _gradientBackground(
          context,
        );


      case BackgroundType.defaultBackground:

        return _defaultBackground(
          context,
        );
    }
  }


  static Widget _defaultBackground(
    BuildContext context,
  ) {

    final theme =
        Theme.of(context);


    final isDark =
        theme.brightness ==
            Brightness.dark;


    return ColoredBox(

      color: isDark

          ? const Color(
              0xFF111111,
            )

          : const Color(
              0xFFF5F5F5,
            ),
    );
  }


  static Widget _gradientBackground(
    BuildContext context,
  ) {

    final theme =
        Theme.of(context);


    final isDark =
        theme.brightness ==
            Brightness.dark;


    return DecoratedBox(

      decoration:
          BoxDecoration(

        gradient:
            LinearGradient(

          begin:
              Alignment.topLeft,


          end:
              Alignment.bottomRight,


          colors: isDark

              ? const [

                  Color(
                    0xFF151515,
                  ),

                  Color(
                    0xFF252525,
                  ),
                ]

              : const [

                  Color(
                    0xFFF5F5F5,
                  ),

                  Color(
                    0xFFE8E8E8,
                  ),
                ],
        ),
      ),
    );
  }
}
