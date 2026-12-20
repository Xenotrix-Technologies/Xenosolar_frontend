import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/presentation/auth/pages/company_code_page.dart';
import 'package:xeno_crm_flutter/presentation/auth/pages/login_page.dart';
import 'package:xeno_crm_flutter/presentation/auth/pages/login_page_mobile.dart';
import 'package:xeno_crm_flutter/presentation/auth/pages/splash_screen.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_details_page.dart';
import 'package:xeno_crm_flutter/presentation/feedback/pages/feedback_page.dart';
import 'package:xeno_crm_flutter/presentation/leads/pages/bulk_importing_screen.dart';
import 'package:xeno_crm_flutter/presentation/leads/pages/lead_search_page.dart';
import 'package:xeno_crm_flutter/presentation/reports/pages/report_catalog.dart';
import 'package:xeno_crm_flutter/presentation/shell/pages/home_page_mobile.dart';
import 'package:xeno_crm_flutter/presentation/shell/pages/homepage.dart';

final GoRouter appRouter = GoRouter(
  debugLogDiagnostics: true,
  initialLocation: RouteNames.splash,
  routes: [
    GoRoute(
      path: RouteNames.splash,
      pageBuilder: (context, state) {
        return fadeTransition(const SplashScreen());
      },
    ),
    GoRoute(
      path: CompanyCodePage.route,
      pageBuilder: (context, state) {
        return fadeTransition(const CompanyCodePage());
      },
    ),
    GoRoute(
      path: RouteNames.login,
      pageBuilder: (context, state) {
        return fadeTransition(
          AppStyles.isWebScreen(context)
              ? const LoginPage()
              : const LoginPageMobile(),
        );
      },
    ),
    GoRoute(
      path: RouteNames.home,
      pageBuilder: (context, state) {
        return fadeTransition(
          AppStyles.isWebScreen(context)
              ? const HomePage()
              : const HomePageMobile(),
        );
      },
    ),
    GoRoute(
      path: RouteNames.bulkImport,
      pageBuilder: (context, state) {
        return fadeTransition(const BulkImportScreen());
      },
    ),
    GoRoute(
      path: RouteNames.leadSearch,
      pageBuilder: (context, state) {
        return fadeTransition(const LeadSearchPage());
      },
    ),
    GoRoute(
      path: '${RouteNames.customerDetails}:customerId/:report',
      pageBuilder: (context, state) {
        return fadeTransition(
          CustomerDetailsScreen(
            customerId: state.pathParameters['customerId'] ?? '0',
            report: state.pathParameters['report'] ?? 'false',
          ),
        );
      },
    ),
    GoRoute(
      path: '${RouteNames.customerDetailMobile}:customerId/:isLead',
      pageBuilder: (context, state) {
        return fadeTransition(
          CustomerDetailsScreen(
            customerId: state.pathParameters['customerId'] ?? '0',
            report: state.pathParameters['isLead'] ?? 'false',
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.workReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.workReports()),
    ),
    GoRoute(
      path: '${RouteNames.workReport}/:userId',
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.workReports()),
    ),
    GoRoute(
      path: RouteNames.enquirySourceReports,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.enquirySourceReports()),
    ),
    GoRoute(
      path: '${RouteNames.enquirySourceReports}/:userId',
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.enquirySourceReports()),
    ),
    GoRoute(
      path: RouteNames.feedback,
      pageBuilder: (context, state) => fadeTransition(
        FeedbackPage(
          customerId: state.uri.queryParameters['customerId'] ?? '0',
          taskId: state.uri.queryParameters['taskId'] ?? '0',
        ),
      ),
    ),
    GoRoute(
      path: RouteNames.expenseReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.expenseReports()),
    ),
    GoRoute(
      path: RouteNames.stockReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.stockReports()),
    ),
    GoRoute(
      path: RouteNames.taskSummaryReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.taskSummaryReports()),
    ),
    GoRoute(
      path: RouteNames.leadStatusReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.salesPipeline()),
    ),
    GoRoute(
      path: RouteNames.customerOutstandingReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.customerOutstandingReports()),
    ),
    GoRoute(
      path: RouteNames.stockUseReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.stockUseReports()),
    ),
    GoRoute(
      path: RouteNames.stockReturnReport,
      pageBuilder: (context, state) =>
          fadeTransition(ReportCatalog.stockReturnReports()),
    ),
  ],
);

Page fadeTransition(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (context, a, b, child) => CupertinoPageTransition(
      linearTransition: true,
      primaryRouteAnimation: a,
      secondaryRouteAnimation: b,
      child: child,
    ),
  );
}
