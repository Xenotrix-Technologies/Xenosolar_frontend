# Theme Audit: `xeno_crm_flutter`

> **Phase 1 Audit (Report Only)** — Inventory of all color definitions, hardcoded color usages, theme configuration, gradients, shadows, charts, status badges, and SVG/image assets in `xeno_crm_flutter`, mapped to the **"xeno"** 60/30/10 palette.

---

## 1. Target "xeno" Palette & Contrast Check

| Token | Hex | Role |
| :--- | :--- | :--- |
| **Ink** | `#020715` | Primary text on light surfaces, emphasis surfaces, secondary/accent dark |
| **Navy** | `#22293E` | App bars, drawers, bottom nav, primary buttons, dark headers |
| **Slate** | `#5A5A66` | Secondary text (14sp+ or on light surface tint), hints, functional icons |
| **Grey** | `#6B6B6A` | Dividers, borders, disabled states, decorative icons (never body text) |
| **Silver** | `#CAC9CA` | Dominant 60% scaffold/page/list/sheet background & foreground on dark |

### WCAG 2.1 Contrast Ratios (Measured)

| Foreground -> Background | Ratio | WCAG AA (4.5:1 body / 3.0:1 large) |
| :--- | :--- | :--- |
| Ink (`#020715`) -> Silver (`#CAC9CA`) | **12.19:1** | Pass (AAA) |
| Navy (`#22293E`) -> Silver (`#CAC9CA`) | **8.74:1** | Pass (AAA) |
| Silver (`#CAC9CA`) -> Navy (`#22293E`) | **8.74:1** | Pass (AAA) |
| Silver (`#CAC9CA`) -> Ink (`#020715`) | **12.19:1** | Pass (AAA) |
| Slate (`#5A5A66`) -> Silver (`#CAC9CA`) | **4.12:1** | **Borderline / Fail for <18sp normal text** (Pass 3:1 large) |
| Slate (`#5A5A66`) -> Light Silver tint (`#DCDCDD`) | **4.96:1** | Pass (AA) |
| Grey (`#6B6B6A`) -> Silver (`#CAC9CA`) | **3.23:1** | **Fail for body text** (Use only for borders/dividers/disabled/decorative) |

---

## 2. Current Theme & Switching Inventory

- **[lib/constants/app_theme.dart](file:///d:/Lyf/Repos/CRM/xeno_crm_flutter/lib/constants/app_theme.dart)**:
  - `AppTheme.seedColor = Color.fromARGB(255, 0, 90, 69)` (teal-green seed, unused by most hardcoded widgets).
  - `AppTheme.lightTheme` uses `ColorScheme.fromSeed(seedColor: seedColor)` and `PlusJakartaSans` `TextTheme`, with **no component themes** (`AppBarTheme`, `CardTheme`, `ElevatedButtonTheme`, `InputDecorationTheme`, `BottomNavigationBarTheme`, `DialogTheme`, `TabBarTheme`, `ChipTheme`, `SwitchTheme`, `DividerTheme`).
- **Theme Switching**:
  - `main.dart` only passes `theme: AppTheme.lightTheme` (no `darkTheme` or `themeMode` switcher).
  - `lib/presentation/widgets/common/ui_helpers.dart:9` has a single `Theme.of(context).brightness == Brightness.dark` check.

---

## 3. Codebase Color Usage Summary (`lib/`, excluding generated `.freezed.dart`)

| Category | Count | Details |
| :--- | :--- | :--- |
| `Color(0x...)` / `Color.fromARGB(...)` / `Color.fromRGBO(...)` | **1,064** | Scattered across `constants/` and `presentation/` |
| `Colors.*` | **2,367** | Dominated by `Colors.white` (846), `Colors.grey` (474), `Colors.black` (269), `Colors.red` (209), `Colors.blue` (157), `Colors.black87` (139), `Colors.transparent` (86), `Colors.green` (80), `Colors.orange` (40) |
| `.withOpacity(...)` / `.withValues(...)` | **520** | Mostly `.withOpacity(...)` (deprecated in current Flutter SDK) |
| `LinearGradient` / `RadialGradient` / `SweepGradient` | **14** | Auth pages (`company_code_page`, `login_page`, `login_page_mobile`, `splash_screen`), `dashboard_page`, `customer_outstanding_summary_tab` (4x), `feedback_page`, `inventory_list_item`, `lead_page`, `process_flow_dialog`, `side_drawer_mobile` |
| `BoxShadow` / `Shadow` | **421** | Card/dialog/button shadows using `Colors.black` / `Colors.grey` opacity |

---

## 4. `AppColors` & Hardcoded Color Role Mapping

### Existing `AppColors` (`lib/constants/app_colors.dart`)

| Current Token | Current Hex | Usage Count | Role | Proposed "xeno" Replacement |
| :--- | :--- | :--- | :--- | :--- |
| `scaffoldColor` | `#F6F7F9` | 30 | Scaffold / page background | Silver (`#CAC9CA`) |
| `whiteColor` | `#FFFFFF` | 190 | Card / dialog / sheet / inverse text | Light Silver tint (`#DCDCDD`) for elevated surfaces; Silver (`#CAC9CA`) on dark |
| `surfaceGrey` | `#F4F7FA` | 41 | Secondary container / subtle surface | Silver (`#CAC9CA`) or `#D4D3D4` |
| `commonBackgroundColor`, `grey` | `#E9EDF1` | 50 | Muted container / chip bg | Silver (`#CAC9CA`) / `#BEBDBE` |
| `grey300` | `#EFF2F5` | 6 | Subtle divider / fill | `#BEBDBE` |
| `textBlack` | `#172230` | 284 | Primary text | Ink (`#020715`) |
| `commonTextColor` | `#000000` | 0 (direct) | Primary text | Ink (`#020715`) |
| `textBlue800`, `primaryViolet` | `#152D70` | 56 | Dark brand / header / primary emphasis | Navy (`#22293E`) or Ink (`#020715`) |
| `primaryBlue`, `secondaryBlue`, `appViolet` | `#5499D9` | 828 | Primary accent / active states / buttons | Navy (`#22293E`) |
| `bluebutton`, `darkBlue` | `#1A7AE8` / `#5497E3` | 134+ | Primary CTA buttons | Navy (`#22293E`) with Silver (`#CAC9CA`) text |
| `buttonBackgroundColor` | `#A2C6EB` | 1 | Soft button / highlight bg | `#9EA1AA` or Navy tint |
| `lightBlueColor`, `lightBlueColor2` | `#E5F0FF` / `#E8F4FF` | 4 | Selected row / info tint | `#D4D3D4` or Navy 10% tint |
| `textGrey3` | `#607085` | 200 | Secondary text / icons | Slate (`#5A5A66`) |
| `textGrey4`, `darkGrey`, `textGrey1` | `#7D8B9B` / `#8E97A3` / `#8D8D8D` | 154 | Muted hints / disabled / icons | Grey (`#6B6B6A`) (borders/icons) or Slate (`#5A5A66`) (text 14sp+) |
| `textGrey2` | `#C2C9D0` | 89 | Borders / dividers | Grey (`#6B6B6A`) |
| `techityfyGrey` | `#005A45` | 0 (seed) | Old brand seed | Navy (`#22293E`) |
| `textRed`, `btnRed` | `#FF3B30` / `#AE392D` | 90 | **Semantic Error / Delete** | *Open Decision (see Section 6)* |
| `textGreen`, `darkGreen`, `statusGreen`, `lightGreen`, `green` | `#34C759` / `#27A127` / `#407537` / `#D9FAD9` / `#ACD5A5` | 13 | **Semantic Success** | *Open Decision (see Section 6)* |
| `textYellow` | `#FF9500` | 0 (direct) | **Semantic Warning** | *Open Decision (see Section 6)* |
| `statusColor` | `#F1D4CD` | 2 | **Status Badge** | *Open Decision (see Section 6)* |
| `violet` | `#6A0DAD` | 0 (direct) | Accent / category | *Open Decision (see Section 6)* |

### Top Hardcoded `Color(0x...)` & `Colors.*` Literals Outside `AppColors`

| Literal | Count | Typical Role | Proposed Replacement |
| :--- | :--- | :--- | :--- |
| `Colors.white` / `Color(0xFFFFFFFF)` | 860 | Card/dialog bg, text on dark buttons | `Theme.of(context).colorScheme.surface` (`#DCDCDD`) or `onPrimary` (`#CAC9CA`) |
| `Color(0xFF64748B)` | 147 | Secondary text / icons | Slate (`#5A5A66`) |
| `Color(0xFFE2E8F0)` / `Color(0xFFCBD5E1)` / `Color(0xFFD0D5DD)` | 203 | Input borders / dividers | Grey (`#6B6B6A`) |
| `Color(0xFF1E293B)` / `Color(0xFF334155)` / `Colors.black87` / `Colors.black` | 500 | Primary text / headings | Ink (`#020715`) |
| `Color(0xFFF1F5F9)` / `Color(0xFFF8FAFC)` / `Color(0xFFF6F7F9)` | 135 | Page / container bg | Silver (`#CAC9CA`) / Light Silver (`#DCDCDD`) |
| `Color(0xFF1A7AE8)` / `Color(0xFF3B82F6)` / `Color(0xFF152D70)` / `Colors.blue` | 221 | Primary buttons / links / active icons | Navy (`#22293E`) |
| `Colors.grey` / `Color(0xFF94A3B8)` / `Color(0xFF8E97A3)` | 514 | Borders, disabled, hints | Grey (`#6B6B6A`) / Slate (`#5A5A66`) |
| `Colors.red` / `Color(0xFFEF4444)` / `Color(0xFFFF3B30)` / `Colors.green` / `Colors.orange` | 350+ | Errors, success, warnings, status | *Open Decision (see Section 6)* |

---

## 5. Charts, Status Badges, and Assets

- **Charts (`lib/presentation/dashboard/widgets/`)**:
  - `chart.dart` (10 series), `financial_report_graph.dart` (3 series), `lead_enquiry_for_report_card.dart` (2 series), `weekly_report_card.dart` (2 series) using `syncfusion_flutter_charts`.
- **Status Badges & Avatars (`lib/constants/app_colors.dart`)**:
  - `StatusUtils.getStatusColor`, `getStatusTextColor`, `getTaskColor`, `getTaskTextColor`, `getStatusMobileColor` (Completed=green, In Progress=orange, default=red).
  - `getAvatarColor` cycles through 10 Material colors (`blue`, `purple`, `orange`, `teal`, `pink`, `indigo`, `green`, `deepOrange`, `cyan`, `brown`).
  - `AppColors.parseColor` parses dynamic API hex/ARGB strings for backend-driven status/stage colors.
- **SVG Assets (`assets/icons/` & `assets/images/`, 23 SVGs total)**:
  - Hardcoded hex fills found in 22 SVGs: `#1863D3` (blue: `icon_camera`, `dashboard_icon`, `Filter`, `Leads`), `#607085` / `#7D8B9B` / `#758CA3` (slate-grey), `#141B34` / `#172230` / `#292D32` / `#000000` (dark), `#A2C6EB` / `#E9EDF1` (`profile_icon.svg`).
- **Raster Images (`assets/images/`, 80 PNGs + 35 JPGs)**:
  - Includes `app_logo.png` and `assets/images/logo.png` (and remote company branding logos fetched via `AuthBloc`), plus numbered/module icons (`1.png`–`13.png`, `amc.png`, `checklist.png`, etc.).

---

## 6. Roles Not Covered by the "xeno" Palette (Decisions Needed Before Phase 2)

1. **Semantic Colors (Success, Error, Warning, Info)**:
   - The 5-color "xeno" palette is strictly neutral/navy-grey. Keeping functional semantic colors (e.g. muted/accessible `#2E7D32` green for success, `#C62828` / `#AE392D` red for error/destructive, `#B45309` amber for warning, `#22293E` Navy for info) vs forcing everything into monochrome?
2. **Chart Series & Status Chips / Priority / Lead-Stage Tags (`StatusUtils`, `getAvatarColor`, `SfCartesianChart`/`SfCircularChart`)**:
   - Should chart series and status chips use tonal shades of the xeno palette (Ink/Navy/Slate/Grey/Silver) or a dedicated harmonious semantic/categorical accent set? (Note: `AppColors.parseColor` renders backend-supplied status colors.)
3. **Slate (`#5A5A66`) on Silver (`#CAC9CA`) Contrast (4.12:1)**:
   - Measured contrast is **4.12:1**, which passes WCAG AA Large (14sp bold / 18sp+) but is slightly below 4.5:1 for normal <18sp body text, while on a lighter surface tint (`#DCDCDD`) it reaches **4.96:1**. Should we use `#5A5A66` only on `#DCDCDD` surfaces / 14sp+ bold text, and `#020715` (Ink) for smaller body text on `#CAC9CA`?
4. **SVGs & Brand Logos**:
   - Should we recolor the 22 `.svg` icons' hardcoded `#1863D3` blue / `#000000` fills to Navy (`#22293E`) / Slate (`#5A5A66`) / Ink (`#020715`) (or apply `ColorFilter` via theme), and leave `app_logo.png` / `logo.png` untouched?
