import 'package:flutter/material.dart';

import '../models/weather_data.dart';

class FavoriteLocationCard extends StatefulWidget {
  final List<FavoriteLocation> locations;

  final int selectedIndex;

  final ValueChanged<int> onSelected;

  const FavoriteLocationCard({
    super.key,
    required this.locations,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  State<FavoriteLocationCard> createState() =>
      _FavoriteLocationCardState();
}

class _FavoriteLocationCardState
    extends State<FavoriteLocationCard> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(
      initialPage: widget.selectedIndex,
    );
  }

  @override
  void didUpdateWidget(
    covariant FavoriteLocationCard oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedIndex !=
        widget.selectedIndex) {
      if (_pageController.hasClients &&
          _pageController.page?.round() !=
              widget.selectedIndex) {
        _pageController.animateToPage(
          widget.selectedIndex,
          duration: const Duration(
            milliseconds: 250,
          ),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme =
        Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          '地点',
          style: textTheme.titleMedium,
        ),

        const SizedBox(
          height: 12,
        ),

        SizedBox(
          height: 50,

          child: PageView.builder(
            controller: _pageController,

            itemCount:
                widget.locations.length,

            onPageChanged: widget.onSelected,

            itemBuilder: (
              context,
              index,
            ) {
              return Center(
                child: Text(
                  widget.locations[index].name,

                  style:
                      textTheme.titleLarge,
                ),
              );
            },
          ),
        ),

        const SizedBox(
          height: 8,
        ),

        // ページ位置を示すドット
        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: List.generate(
            widget.locations.length,
            (index) {
              final isSelected =
                  index ==
                  widget.selectedIndex;

              return AnimatedContainer(
                duration: const Duration(
                  milliseconds: 200,
                ),

                margin:
                    const EdgeInsets.symmetric(
                  horizontal: 3,
                ),

                width: isSelected
                    ? 16
                    : 6,

                height: 6,

                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context)
                          .colorScheme
                          .onSurface
                      : Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withValues(
                            alpha: 0.4,
                          ),

                  borderRadius:
                      BorderRadius.circular(3),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
