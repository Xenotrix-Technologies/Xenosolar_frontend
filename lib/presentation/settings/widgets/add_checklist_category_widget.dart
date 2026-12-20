import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/checklist_category_model.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class AddCheckListCategoryPage extends StatefulWidget {
  CheckListCategoryModel checkListCategoryModel = CheckListCategoryModel();

  AddCheckListCategoryPage({
    super.key,
    required this.checkListCategoryModel,
  });

  @override
  State<AddCheckListCategoryPage> createState() =>
      _AddCheckListCategoryPageState(checkListCategoryModel);
}

class _AddCheckListCategoryPageState extends State<AddCheckListCategoryPage> {
  _AddCheckListCategoryPageState(this.checkListCategoryModel);
  final categoryController = TextEditingController();
  CheckListCategoryModel checkListCategoryModel = CheckListCategoryModel();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (checkListCategoryModel.checkListCategoryId.isGreaterThanZero()) {
        categoryController.text =
            checkListCategoryModel.checkListCategoryName ?? "";
      }
    });
    super.initState();
  }

  void showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cannot save',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.appViolet,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsFormBloc>();

    return AlertDialog(
      backgroundColor: AppColors.surfaceLight,
      title: Row(
        children: [
          Text(
            checkListCategoryModel.checkListCategoryId.isGreaterThanZero()
                ? 'Edit checkList item'
                : 'Add checkList item',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              categoryController.clear();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.close),
          )
        ],
      ),
      content: Container(
        color: AppColors.surfaceLight,
        width: AppStyles.isWebScreen(context)
            ? MediaQuery.sizeOf(context).width / 2
            : MediaQuery.sizeOf(context).width,
        height: MediaQuery.sizeOf(context).height / 6,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      readOnly: false,
                      height: 54,
                      controller: categoryController,
                      hintText: 'Item Name*',
                      labelText: '',
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
      actions: [
        CustomElevatedButton(
          buttonText: 'Cancel',
          onPressed: () {
            categoryController.clear();
            Navigator.pop(context);
          },
          radius: 4,
          backgroundColor: AppColors.whiteColor,
          borderColor: AppColors.silver,
          textColor: AppColors.navy,
        ),
        CustomElevatedButton(
          buttonText: 'Save',
          onPressed: () async {
            if (categoryController.text.trim().isEmpty) {
              showErrorDialog(context, "Please enter valid item");
              return;
            } else {
              checkListCategoryModel.checkListCategoryName =
                  categoryController.text;
              settingsProvider.addCheckListCategory(
                context: context,
                categoryModel: checkListCategoryModel,
              );
            }
          },
          radius: 4,
          backgroundColor: AppColors.secondaryBlue,
          borderColor: AppColors.secondaryBlue,
          textColor: AppColors.whiteColor,
        ),
      ],
    );
  }
}
