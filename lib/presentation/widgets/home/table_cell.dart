import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';

class TableWidget extends StatelessWidget {
  final String title;
  final Widget? data;
  final Color color;
  final double? fontSize;
  final double? width;
  final int flex;
  final EdgeInsetsGeometry? padding;
  final Alignment alignment;
  final int maxLines;

  const TableWidget({
    super.key,
    this.title = '',
    this.data,
    this.color = AppColors.navy,
    this.fontSize,
    this.width,
    this.flex = 0,
    this.padding,
    this.alignment = Alignment.centerLeft,
    this.maxLines = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (data != null) {
      return width == null
          ? Expanded(
              flex: flex,
              child: Padding(
                  padding: padding ??
                      const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 16.0),
                  child: Align(alignment: alignment, child: data)),
            )
          : SizedBox(
              width: width,
              child: Padding(
                  padding: padding ??
                      const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 16.0),
                  child: Align(alignment: alignment, child: data)),
            );
    } else {
      return width == null
          ? Expanded(
              flex: flex,
              child: Padding(
                padding: padding ??
                    const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 16.0),
                child: Align(
                  alignment: alignment,
                  child: Text(title,
                      overflow: TextOverflow.visible,
                      maxLines: maxLines,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: color,
                          fontSize: fontSize)),
                ),
              ),
            )
          : SizedBox(
              width: width,
              child: Padding(
                padding: padding ??
                    const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 16.0),
                child: Align(
                  alignment: alignment,
                  child: Text(title,
                      overflow: TextOverflow.visible,
                      maxLines: maxLines,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: color,
                          fontSize: fontSize)),
                ),
              ),
            );
    }
  }
}

