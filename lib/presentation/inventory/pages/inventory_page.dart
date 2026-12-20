import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/expense_bloc.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/category_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/inventory_Customer_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/item_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/purchase_screen.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/sales_screen.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/supplier_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/unit_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/stock_use_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/pages/stock_return_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/side_drawer_mobile.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/custom_filter_button.dart';

import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_item.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_supplier_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/purchase_widget.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/sales_widget.dart';
import 'package:xeno_crm_flutter/presentation/settings/widgets/add_category_widget.dart';
import 'package:xeno_crm_flutter/presentation/settings/pages/add_unit_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_customer_page.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_stock_use.dart';
import 'package:xeno_crm_flutter/presentation/inventory/widgets/add_stock_return_page.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final TextEditingController _purchaseSearchController = TextEditingController();
  final TextEditingController _salesSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _purchaseSearchController.dispose();
    _salesSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = context.watch<PermissionBloc>().state;
    final isMobile = !AppStyles.isWebScreen(context);
    final expenseProvider = context.watch<ExpenseBloc>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,

      drawer: isMobile ? const SidebarDrawer() : null,


      body: isMobile
          ? _buildMobileLayout(expenseProvider, permissionState)
          : _buildDesktopLayout(expenseProvider, permissionState),
    );
  }

  Widget _buildMobileLayout(ExpenseBloc expenseProvider, PermissionState permissionState) {
    final List<String> menuItems = _getMenuItems(permissionState);
    return Column(
      children: [
        // Premium Header Row
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.sort_rounded,
                    color: AppColors.navy,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Inventory',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const Spacer(),
              _buildAddButton(context, expenseProvider, permissionState),
            ],
          ),
        ),
        // Futuristic Tab Selector
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(
            color: AppColors.surfaceLight,
          ),
          child: BlocBuilder<ExpenseBloc, ExpenseState>(builder: (context, child) { final expenseProvider = context.watch<ExpenseBloc>();
              return Container(
                height: 44, // Increased height for a better touch target
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(menuItems.length, (index) {
                      final title = menuItems[index];
                      final isSelected = expenseProvider.selectedMenu == title;
                      return GestureDetector(
                        onTap: () => expenseProvider.setSelectedMenu(title),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: isSelected ? AppColors.surfaceLight : AppColors.transparent,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.ink.withValues(alpha: 0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? AppColors.textBlue800 : AppColors.navy,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(ExpenseBloc expenseProvider, PermissionState permissionState) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 250,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            border: Border(
              right: BorderSide(
                color: AppColors.surfaceMuted,
                width: 1,
              ),
            ),
          ),
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () {
                          ScaffoldState? parent;
                          context.visitAncestorElements((element) {
                            if (element is StatefulElement &&
                                element.state is ScaffoldState) {
                              ScaffoldState scaffold =
                                  element.state as ScaffoldState;
                              if (scaffold.hasDrawer) {
                                parent = scaffold;
                                return false;
                              }
                            }
                            return true;
                          });
                          parent?.openDrawer();
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.sort,
                            size: 20,
                            color: AppColors.secondaryBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Inventory',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              ..._getMenuItems(permissionState).map((title) => _buildMenuItem(title)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (expenseProvider.selectedMenu == 'Purchase' || expenseProvider.selectedMenu == 'Sales')
                      _buildDesktopSearchAndFilter(expenseProvider),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: _buildAddButton(context, expenseProvider, permissionState),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<String> _getMenuItems(PermissionState permissionState) {
    List<String> items = [];
    if (permissionState.menuIsViewMap[43].toString() == '1') items.add('Item');
    if (permissionState.menuIsViewMap[44].toString() == '1') items.add('Purchase');
    if (permissionState.menuIsViewMap[45].toString() == '1') items.add('Supplier');
    if (permissionState.menuIsViewMap[46].toString() == '1') items.add('Category');
    if (permissionState.menuIsViewMap[47].toString() == '1') items.add('Unit');
    if (permissionState.menuIsViewMap[87].toString() == '1') items.add('Sales');
    if (permissionState.menuIsViewMap[78].toString() == '1') items.add('Stock Use');
    if (permissionState.menuIsViewMap[79].toString() == '1') items.add('Stock Return');
    if (permissionState.menuIsViewMap[143].toString() == '1') items.add('Customer');
    return items;
  }

  Widget _buildMenuItem(String title) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(builder: (context, child) { final settings = context.watch<ExpenseBloc>();
        final isSelected = settings.selectedMenu == title;
        return InkWell(
          onTap: () => settings.setSelectedMenu(title),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: isSelected ? AppColors.silver : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  color: isSelected ? AppColors.primaryBlue : AppColors.greyMid,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return BlocBuilder<ExpenseBloc, ExpenseState>(builder: (context, child) { final settings = context.watch<ExpenseBloc>();
        switch (settings.selectedMenu) {
          case 'Item':
            return const ItemPage();
          case 'Purchase':
            return const PurchaseScreen();
          case 'Supplier':
            return const SupplierPage();
          case 'Sales':
            return const SalesScreen();
          case 'Stock Use':
            return const StockUsePage(customerId: 0);
          case 'Stock Return':
            return const StockReturnPage(customerId: 0);
          case 'Category':
            return const CategoryPage();
          case 'Unit':
            return const UnitPage();
          case 'Customer':
            return const CustomerPage();
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildDesktopSearchAndFilter(ExpenseBloc provider) {
    bool isPurchase = provider.selectedMenu == 'Purchase';
    bool isSales = provider.selectedMenu == 'Sales';

    if (!isPurchase && !isSales) return const SizedBox.shrink();

    TextEditingController controller = isPurchase ? _purchaseSearchController : _salesSearchController;

    // Sync clear if reset from filter panel
    if (isPurchase && provider.search.isEmpty && controller.text.isNotEmpty && !FocusScope.of(context).hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.clear();
      });
    } else if (isSales && provider.searchSales.isEmpty && controller.text.isNotEmpty && !FocusScope.of(context).hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.clear();
      });
    }

    return Row(
      children: [
        Container(
          width: 250,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.ink.withValues(alpha: 0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
          ),
          child: TextField(
            controller: controller,
            onSubmitted: (query) {
              if (isPurchase) {
                provider.setSearchCriteria(
                    query, provider.fromDateS, provider.toDateS, provider.status, provider.enquiryForS);
                provider.getPurchaseDataMaster(context);
              } else if (isSales) {
                provider.setSearchCriteriaSales(
                    query, provider.fromDateSSales, provider.toDateSSales, provider.status, provider.enquiryForS);
                provider.getSalesMaster(context);
              }
            },
            onChanged: (val) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.navy),
                      onPressed: () {
                        controller.clear();
                        if (isPurchase) {
                          provider.setSearchCriteria(
                              '', provider.fromDateS, provider.toDateS, provider.status, provider.enquiryForS);
                          provider.getPurchaseDataMaster(context);
                        } else {
                          provider.setSearchCriteriaSales(
                              '', provider.fromDateSSales, provider.toDateSSales, provider.status, provider.enquiryForS);
                          provider.getSalesMaster(context);
                        }
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 16),
        CustomFilterButton(
          onPressed: () {
            if (isPurchase) {
              provider.toggleFilter();
            } else if (isSales) {
              provider.toggleFilterSales();
            }
          },
          isFilter: isPurchase ? provider.isFilter : provider.isFilterSales,
        ),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context, ExpenseBloc expenseProvider,
      PermissionState permissionState) {
    // Determine the action based on selected tab
    VoidCallback? onTap;
    int menuId = 0;

    switch (expenseProvider.selectedMenu) {
      case 'Item':
        menuId = 43;
        onTap = () => _showAddItemDialog(context);
        break;
      case 'Purchase':
        menuId = 44;
        onTap = () => _showAddPurchaseDialog(context);
        break;
      case 'Supplier':
        menuId = 45;
        onTap = () => _showAddSupplierDialog(context);
        break;
      case 'Category':
        menuId = 46;
        onTap = () => _showAddCategoryDialog(context);
        break;
      case 'Unit':
        menuId = 47;
        onTap = () => _showAddUnitDialog(context);
        break;
      case 'Customer':
        menuId = 0; // Inventory Customer - skipped permission check to show Add button
        onTap = () => _showAddCustomerDialog(context);
        break;
      case 'Stock Use':
        menuId = 78;
        onTap = () => _showAddStockUseDialog(context);
        break;
      case 'Stock Return':
        menuId = 79;
        onTap = () => _showAddStockReturnDialog(context);
        break;
      case 'Sales':
        menuId = 87;
        onTap = () => _showAddSalesDialog(context);
        break;
    }

    if (onTap == null || (menuId != 0 && permissionState.menuIsSaveMap[menuId] == 0)) {
      return const SizedBox(width: 44, height: 44);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.secondaryBlue,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondaryBlue.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: AppColors.surfaceLight,
          size: 26,
        ),
      ),
    );
  }

  // Helper dialog launchers
  void _showAddItemDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddItemWidget(
          isEdit: false,
          editId: 0,
          item: null,
        ),
      ),
    );
  }

  void _showAddPurchaseDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PurchaseWidget(
          isEdit: false,
          editId: '0',
        ),
      ),
    );
  }

  void _showAddSalesDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SalesWidget(
          isEdit: false,
          editId: '0',
        ),
      ),
    );
  }

  void _showAddSupplierDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddSupplier(
          editId: '0',
          isEdit: false,
        ),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCategoryWidget(
          editId: '0',
          isEdit: false,
        ),
      ),
    );
  }

  void _showAddUnitDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddUnitWidget(
          editId: '0',
          isEdit: false,
        ),
      ),
    );
  }

  void _showAddCustomerDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCustomer(
          editId: '0',
          isEdit: false,
        ),
      ),
    );
  }

  void _showAddStockUseDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStockUseWidget(
          isEdit: false,
          editId: 0,
          customerId: 0,
        ),
      ),
    );
  }

  void _showAddStockReturnDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStockReturnPage(
          isEdit: false,
          editId: 0,
          customerId: 0,
        ),
      ),
    );
  }
}
