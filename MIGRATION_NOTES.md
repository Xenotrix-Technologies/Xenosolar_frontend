# Migration Notes: `vidyanexis-main` -> `xeno_crm_flutter`

## Status
- **Migration Complete** across all 14 features (`core`, `auth`, `shell`, `dashboard`, `leads`, `customers`, `tasks`, `process_flow`, `forms`, `feedback`, `notifications`, `inventory`, `reports`, and `settings`).
- **Verification**:
  - `dart pub get --offline`: **PASS**
  - `flutter analyze`: **PASS** with **0 analyzer errors** and **0 `unused_import` warnings** (remaining diagnostics are pre-existing `info`/warning lints such as `deprecated_member_use` and `avoid_print`).
  - `flutter build web --no-pub`: **PASS** (`√ Built build\web`).

## Architectural Decisions & Deviations from SOURCE
- **State Management & DI**:
  - Core domain features use `flutter_bloc` registered in `lib/di/injection.dart` (`get_it`) and provided in `lib/main.dart`.
  - All 13 migrated `Cubit<int>` classes were converted to `@freezed` `Bloc<XxxEvent, XxxState>` classes (`freezed_annotation: ^3.0.0`, `freezed: ^3.0.6`, `build_runner: ^2.4.15`) with constructor DI via `get_it`.
  - Shell/navigation UI state (`sidebarProvider`, `homeUiProvider`) uses `flutter_riverpod`.
- **Routing (`go_router` 17.x compatibility)**:
  - Fixed `RouteNames.workReport` and `RouteNames.enquirySourceReports` in `lib/constants/route_names.dart` by removing trailing slashes (`'/workReport'` and `'/enquirySourceReports'`) to satisfy `go_router` 17.1.0's `!route.path.endsWith('/')` assertion, while keeping both base and `/:userId` routes in `lib/presentation/routing/app_router.dart`.
- **Reports Consolidation**:
  - The 59 individual report page files in SOURCE are consolidated into `GenericReportPage` + `ReportCatalog` (`lib/presentation/reports/pages/report_catalog.dart`), backed by `ReportsBloc` / `ReportsRepository`.
- **Tasks & Process Flow**:
  - `TaskPageBloc` (`lib/application/tasks/task_page_bloc.dart`) uses `TaskTypeStatusItem` and `customFieldTaskStatusKey`.

## Preserved Quirks & TODOs
- **Splash Startup Delay**: `AuthBloc._onCheckSplashAuth` awaits `fetchCompanyBranding()` followed by a 1-second `Future.delayed` before navigating to `/login` (preserved from SOURCE).
- **Wasm Compatibility Warnings**: `flutter build web` notes legacy `dart:html` usage via `universal_html` (preserved from SOURCE).
- **Automated Tests**: No unit/widget tests exist in `xeno_crm_flutter/test/` (same as SOURCE).
