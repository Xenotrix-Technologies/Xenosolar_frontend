import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';

class ScrollableMultipleExpansionCard extends StatefulWidget {
  const ScrollableMultipleExpansionCard({
    super.key,
    required this.titles,
    required this.childrens,
    this.initialExpanded = const {0: false},
    this.activeColor = AppColors.navy,
    this.showScrollArrows = true,
    this.controllersCallback,
    this.onTabToggle,
  });

  final List<Widget> titles;
  final List<Widget> childrens;
  final Map<int, bool> initialExpanded;
  final Color activeColor;
  final bool showScrollArrows;
  final Function(List<ExpansibleController>)? controllersCallback;
  final Function(int)? onTabToggle;

  @override
  State<ScrollableMultipleExpansionCard> createState() =>
      _ScrollableMultipleExpansionCardState();
}

class _ScrollableMultipleExpansionCardState
    extends State<ScrollableMultipleExpansionCard> {
  Set<int> expandedIndices = {};
  List<ExpansibleController> controllers = [];
  final ScrollController _scrollController = ScrollController();
  final ScrollController _headerScrollController = ScrollController();
  final List<GlobalKey> _tileKeys = [];
  final bool _isProcessingClick = false;

  @override
  void initState() {
    super.initState();

    controllers = List.generate(
        widget.childrens.length, (index) => ExpansibleController());

    if (widget.controllersCallback != null) {
      widget.controllersCallback!(controllers);
    }
    _tileKeys
        .addAll(List.generate(widget.childrens.length, (index) => GlobalKey()));

    for (int index in widget.initialExpanded.keys) {
      if (widget.initialExpanded[index] == true) {
        expandedIndices.add(index);
      }
    }

    _configureScrollBehavior();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (int i = 0; i < controllers.length; i++) {
        if (expandedIndices.contains(i)) {
          controllers[i].expand();
        } else {
          controllers[i].collapse();
        }
      }
    });
  }

  void _configureScrollBehavior() {
    _headerScrollController.addListener(() {
      if (_headerScrollController.hasClients) {}
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _headerScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.titles.length != widget.childrens.length) {
      throw Exception([
        'titles length and childrens length must be equal condition is not true'
      ]);
    }

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.childrens.length,
          itemBuilder: (context, index) {
            return InkWell(
              onTap: () {
                if (widget.onTabToggle != null) {
                  widget.onTabToggle!(index);
                }
              },
              child: ExpansionTile(
                backgroundColor: AppColors.whiteColor,
                collapsedBackgroundColor: AppColors.whiteColor,
                key: _tileKeys[index],
                tilePadding: EdgeInsets.zero,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                controller: controllers[index],
                title: widget.titles[index],
                initiallyExpanded: expandedIndices.contains(index),
                onExpansionChanged: (isExpanded) {
                  if (widget.onTabToggle != null && !_isProcessingClick) {
                    widget.onTabToggle!(index);
                  }
                },
                children: [widget.childrens[index]],
              ),
            );
          },
        ),
      ],
    );
  }
}
