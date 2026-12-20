# Theme Changelog: "xeno" 60 / 30 / 10 Re-Theme (`xeno_crm_flutter`)

## 1. Core Palette & Role Mapping

| Role | Old Color(s) | New "xeno" Color / Token | Hex |
| :--- | :--- | :--- | :--- |
| **Scaffold / Page Background (60%)** | `#F6F7F9` (`scaffoldColor`), `#F1F5F9`, `#F8FAFC` | `AppColors.silver` / `scaffoldBackgroundColor` | `#CAC9CA` |
| **Elevated Surface (Cards, Dialogs, Inputs)** | `#FFFFFF` (`whiteColor`, `Colors.white`) | `AppColors.surfaceLight` / `ColorScheme.surface` | `#DCDCDD` |
| **Subtle Container / Chip Surface** | `#F4F7FA`, `#E9EDF1`, `#EFF2F5` | `AppColors.surfaceSubtle` / `AppColors.surfaceMuted` | `#D2D1D2` / `#BDBCBF` |
| **Primary / AppBar / Drawer / Bottom Nav / CTA (30%)** | `#152D70`, `#5499D9`, `#1A7AE8`, `#3B82F6`, `#005A45` | `AppColors.navy` / `ColorScheme.primary` | `#22293E` |
| **Primary Text / Emphasis (30%)** | `#172230`, `#1E293B`, `#000000`, `Colors.black87` | `AppColors.ink` / `ColorScheme.onSurface` | `#020715` |
| **On-Dark Foreground (AppBar / CTA text & icons)** | `#FFFFFF`, `Colors.white` | `AppColors.silver` / `ColorScheme.onPrimary` | `#CAC9CA` |
| **Secondary Text & Functional Icons (10%)** | `#607085`, `#64748B`, `Colors.black54` | `AppColors.slate` / `ColorScheme.onSurfaceVariant` | `#5A5A66` |
| **Borders, Dividers, Disabled States (10%)** | `#C2C9D0`, `#E2E8F0`, `#CBD5E1`, `#D0D5DD`, `#8E97A3` | `AppColors.greyMid` / `ColorScheme.outline` | `#6B6B6A` |
| **Success (Approved Semantic)** | `#34C759`, `#27A127`, `#407537` / `#D9FAD9` | `AppColors.success` / `AppColors.successSurface` | `#2E7D32` / `#D7E4D8` |
| **Error / Destructive (Approved Semantic)** | `#FF3B30`, `#AE392D`, `#EF4444` / `#F1D4CD` | `AppColors.error` / `AppColors.errorSurface` | `#AE392D` / `#EAD9D7` |
| **Warning (Approved Semantic)** | `#FF9500`, `Colors.orange`, `Colors.amber` | `AppColors.warning` / `AppColors.warningSurface` | `#B45309` / `#EBE0D4` |
| **Info (Approved Semantic)** | `#E5F0FF`, `#E8F4FF`, `Colors.blue` | `AppColors.info` / `AppColors.infoSurface` | `#22293E` / `#D4D6DC` |
| **Charts & Avatar Badges** | Material primaries (`Colors.blue`, `purple`, etc.) | `AppColors.chartPalette` (8 muted categorical colors) + `AppColors.parseColor` | `#22293E`, `#3E567C`, `#4F7570`, `#8C6D46`, `#7A4B56`, `#5A5A66`, `#4E5D6C`, `#6E5A7A` |

---

## 2. ThemeData & Component Themes Wired (`lib/constants/app_theme.dart`)

- `xenoColorScheme` (`ColorScheme.light`) wired into `AppTheme.lightTheme`.
- Component themes configured: `appBarTheme`, `drawerTheme`, `bottomNavigationBarTheme`, `cardTheme`, `dialogTheme`, `bottomSheetTheme`, `elevatedButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`, `floatingActionButtonTheme`, `inputDecorationTheme`, `tabBarTheme`, `chipTheme`, `switchTheme`, `checkboxTheme`, `dividerTheme`, `snackBarTheme`, `popupMenuTheme`, `listTileTheme`.

---

## 3. WCAG 2.1 Contrast Verification

| Pair | Ratio | Result |
| :--- | :--- | :--- |
| `Ink (#020715)` on `Silver (#CAC9CA)` | **12.19:1** | Pass (AAA) |
| `Navy (#22293E)` on `Silver (#CAC9CA)` | **8.74:1** | Pass (AAA) |
| `Silver (#CAC9CA)` on `Navy (#22293E)` | **8.74:1** | Pass (AAA) |
| `Silver (#CAC9CA)` on `Ink (#020715)` | **12.19:1** | Pass (AAA) |
| `Slate (#5A5A66)` on `SurfaceLight (#DCDCDD)` | **4.96:1** | Pass (AA) |
| `Slate (#5A5A66)` on `Silver (#CAC9CA)` | **4.12:1** | AA Large only (used on `#DCDCDD` cards/inputs or 14sp+ bold; `#020715` Ink used for small body text on `#CAC9CA`) |
| `GreyMid (#6B6B6A)` on `Silver (#CAC9CA)` | **3.23:1** | Borders, dividers, disabled states, decorative icons only (never body text) |

---

## 4. 60 / 30 / 10 Distribution & Screen Notes

- **List Screens, Forms, Dialogs, Navigation**: Follow the 60% Silver (`#CAC9CA` / `#DCDCDD`), 30% Navy/Ink (`#22293E` / `#020715`), 10% Slate/Grey (`#5A5A66` / `#6B6B6A`) split cleanly.
- **Screens that lean slightly off-ratio**:
  - **Auth / Splash / Login (`SplashScreen`, `LoginPage`, `CompanyCodePage`)**: Feature full-bleed dark Navy/Ink brand gradients (>30% dark), preserved per layout parity.
  - **Dashboard (`DashboardPage`)**: Dense multi-card KPI/chart grids lean slightly heavier on `#DCDCDD` elevated card surfaces and `AppColors.chartPalette` series accents.

---

## 5. Verification Summary & Open Decisions

- **Presentation grep**: **0** `Color(0x...)` / `Color.fromARGB` / `Color.fromRGBO`, **0** `Colors.*` (`[A-Za-z0-9_]`), **0** `.withOpacity(` calls remaining in `lib/presentation/`.
- **`flutter analyze`**: **0 errors** (2,242 pre-existing `info`/warning lints; 473 deprecated `withOpacity` warnings resolved).
- **`flutter build web --no-pub`**: Passed (`√ Built build\web`).
- **Assets**: All 23 `.svg` icons and 115 raster images were intentionally left untouched per user decision (A4); some legacy `.svg` icons still contain `#1863D3` blue fills.
