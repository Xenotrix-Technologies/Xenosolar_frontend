# Parity Checklist: `vidyanexis-main` -> `xeno_crm_flutter`

## Verification Gates
- `dart pub get --offline`: **PASS**
- `flutter analyze`: **PASS** (0 errors; 0 `unused_import` warnings; remaining diagnostics are pre-existing `info`/warning lints)
- `flutter build web --no-pub`: **PASS** (`√ Built build\web`)
- `test/`: No automated tests exist in `xeno_crm_flutter/test` (same as SOURCE)

---

## Feature & Flow Parity

| Feature | Screens / Views | State & DI | APIs & Flows | Migrated |
| :--- | :--- | :--- | :--- | :--- |
| **core** | Shared dropdowns, audio recorder/player, image/file upload, permissions, global loader | `DropDownBloc`, `PermissionBloc`, `AudioFileBloc` (`@freezed`), `ImageUploadBloc` (`@freezed`), `get_it` (`injection.dart`) | `ApiClient`, `ApiConfig`, `StorageService`, `CloudflareUpload`, dropdown & upload endpoints | **Yes** |
| **auth** | `SplashScreen`, `CompanyCodePage`, `LoginPage`, `LoginPageMobile` | `AuthBloc` (`AuthRepository`) | `loginCheck`, `getCompanyUrl`, session & branding cache preservation | **Yes** |
| **shell / routing** | `HomePage`, `HomePageMobile`, `SideBarWidget`, `SideDrawerMobile`, `appRouter` | Riverpod (`sidebarProvider`, `homeUiProvider`) | Menu-gated navigation (`menuIsViewMap`), all 18 `RouteNames` + parameterized `/:userId` routes | **Yes** |
| **dashboard** | `DashboardPage` + overview tabs/cards/charts | `DashboardBloc` (`DashboardRepository`) | `dashboardCount`, `leadProgressReport`, `workSummary`, `taskAllocationSummary`, etc. | **Yes** |
| **leads** | `LeadPage`, `LeadPagePhone`, `LeadSearchPage`, `BulkImportScreen`, `EmployeeTracking`, lead drawers/dialogs | `LeadsBloc`, `LeadDetailsBloc`, `LeadCheckInBloc`, `LeadSearchBloc` | `searchLead`, `saveLead`, `deleteLead`, `convertLead`, `bulkImport`, `saveFollowUp`, `checkin`, custom fields | **Yes** |
| **customers** | `CustomerPage`, `CustomerPagePhone`, `CustomerDetailsScreen`, `CustomerDetailPageMobile`, quotation/BOM/invoice/payment/AMC/service/document/refund screens & widgets | `CustomerBloc`, `CustomerDetailsBloc`, `InvoiceTabBloc`, `PaymentScheduleBloc`, `QuotationFormBloc` (`@freezed`), `AmcFormBloc` (`@freezed`), `TaskFormBloc` (`@freezed`), `InvoiceTabFormBloc` (`@freezed`) | Customer CRUD, quotations, BOM, structure materials, payments, schedules, receipts, refunds, invoices, AMC, services, documents | **Yes** |
| **tasks** | `TaskPage`, `TaskSummaryPage`, `TaskDetailsWidget`, `TaskDetailsPagePhone`, `TaskListPageMobile`, `AddTask`, `AddTaskMobile` | `TaskBloc`, `TaskPageBloc` (`@freezed`) | `searchTaskByCustomer`, `changeTaskStatus`, `saveTaskData`, `updateTaskData`, `taskSummary`, `exportTaskByCustomer` | **Yes** |
| **process_flow** | `ProcessFlowPage`, `ChecklistManagementPage`, `ProcessFlowAddWidget`, `ProcessFlowDialog` | `ProcessFlowBloc`, `ProcessFlowFormBloc` (`@freezed`) | `getAllProcessFlow`, `saveProcessFlow`, `deleteProcessFlowById`, `getTaskTypesOfProcessFlow`, `getDocumentChecklistDetails` | **Yes** |
| **forms** | `FormBuilderPage`, `FormsTabWidget`, `CustomFormFillerView` | `FormSettingsBloc`, `FormsRepository` | `saveFormData`, `searchFormData`, `getFormDataDetails`, `saveTaskFormData`, `getFormPrintPdf` | **Yes** |
| **feedback** | `FeedbackPage` (`/feedback`) | `FeedbackBloc` | Feedback submission & query params (`customerId`, `taskId`) | **Yes** |
| **notifications** | `NotificationsPage`, `NotificationOverlay`, `NotificationNavigationHelper` | `NotificationBloc`, `SocketService`, `FcmService` | Socket.IO notifications + FCM deep-linking to lead/customer/task views | **Yes** |
| **inventory** | `InventoryPage`, `ItemPage`, `CategoryPage`, `UnitPage`, `SupplierPage`, `InventoryCustomerPage`, `PurchaseScreen`, `SalesScreen`, `StockScreen`, `StockUsePage`, `StockReturnPage`, `ExpenseManagement` | `InventoryBloc`, `ExpenseBloc` (`@freezed`), `StockUseBloc` (`@freezed`), `StockReturnBloc` (`@freezed`) | Items, categories, units, suppliers, purchase, sales, stock, stock use, stock return, expense management | **Yes** |
| **reports** | `GenericReportPage` + `ReportCatalog` (36 report views) + `AttendanceReport` + route-accessible reports (`/workReport`, `/enquirySourceReports`, `/expenseReport`, `/stockReport`, `/taskSummaryReport`, `/leadStatusReport`, `/customerOutstandingReport`, `/stockUseReport`, `/stockReturnReport`) | `ReportsBloc` (`ReportsRepository`), `AttendanceReportBloc` (`@freezed`) | All report search/fetch & attendance check-in/out endpoints | **Yes** |
| **settings** | `SettingsPage`, `BranchPage`, `DepartmentPage`, `LocationPage`, `ProjectScreen`, `ProjectTypeScreen`, `StagePage`, `StatusPage`, `TaskType`, `DocumentType`, `ChecklistType/Category/Item`, `CustomField`, `EnquiryFor/Source`, `SourceCategoryPage`, `ExpenseType`, `FormContent`, `PermissionHandlingPage`, `UserContentPage`, `CompanyDetails`, `CampaignContent`, `VersionPage` | `SettingsBloc`, `SettingsFormBloc` (`@freezed`) | All settings CRUD & menu permission endpoints | **Yes** |
