import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class CommonReportWidget extends StatefulWidget {
  const CommonReportWidget({
    super.key,
    required this.title,
    required this.count,
    required this.label,
    required this.image,
    required this.index,
    required this.id,
  });
  final String title;
  final String count;
  final String label;
  final int index;
  final int id;
  final String image;

  @override
  State<CommonReportWidget> createState() => _CommonReportWidgetState();
}

class _CommonReportWidgetState extends State<CommonReportWidget> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onHover: (widget.id == 11 || widget.id == 12)
          ? null
          : (hovering) {
              setState(() {
                isHovered = hovering;
              });
            },
      onTap: (widget.id == 11 || widget.id == 12)
          ? null
          : () {
              if (widget.id == 1) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(title: 'Lead Report');
                  },
                ));
              }
              if (widget.id == 2) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(
                        title: 'Followup Reports');
                  },
                ));
              }
              if (widget.id == 3) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(
                        title: 'Conversion Reports');
                  },
                ));
              }
              if (widget.id == 4) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(title: 'Task Reports');
                  },
                ));
              }
              if (widget.id == 5) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(
                        title: 'Service Reports');
                  },
                ));
              }
              if (widget.id == 6) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(title: 'AMC Reports');
                  },
                ));
              }
              if (widget.id == 7) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (context) {
                    return const UnmigratedFeaturePage(
                        title: 'Quotation Reports');
                  },
                ));
              }
            },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            boxShadow: const [BoxShadow(color: AppColors.surfaceMuted, blurRadius: 5)],
            color: isHovered ? AppColors.buttonBackgroundColor : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4)),
        child: ListTile(
          leading: Image.asset(widget.image),
          title: Text(widget.title),
          subtitle: RichText(
            text: TextSpan(
                text: widget.count,
                style: AppStyles.getHeadingTextStyle(fontSize: 16),
                children: [
                  TextSpan(
                      text: "  ${widget.label}",
                      style: AppStyles.getHeadingTextStyle(
                          fontSize: 16, fontColor: AppColors.textGrey4))
                ]),
          ),
          trailing: (widget.id == 10 || widget.id == 11)
              ? null
              : const Icon(Icons.arrow_outward_rounded),
        ),
      ),
    );
  }
}
