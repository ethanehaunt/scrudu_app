# Scrúdú — UI/UX Design System

## Brand Direction
Scrúdú should feel modern, academic, clean, and slightly playful — not a generic school-management tool.

Tagline: *Learn. Test. Improve.*

---

## Design System (Centralized)

All tokens live in `lib/core/theme/` — nothing hardcoded in individual widgets.

| File | Controls |
|---|---|
| `colors.dart` | All light + dark color values |
| `text_styles.dart` | All font sizes, weights, and line heights |
| `spacing.dart` | All padding, margin, and button height values |
| `radius.dart` | All border radius values |
| `durations.dart` | All animation durations |
| `shadows.dart` | All elevation and shadow values |
| `app_theme.dart` | Material 3 `ThemeData` built from the above |
| `theme.dart` | Single export — import this everywhere |

Usage: `import 'core/theme/theme.dart'` → access `AppColors.*`, `AppSpacing.*`, `AppTextStyles.*`

---

## Colors

Primary: `#3B82F6` (light) / `#1E40AF` (dark)  
Success: `#16A34A` · Error: `#DC2626` · Warning: `#F97316`  
Background light: `#FFFFFF` · Background dark: `#1F2937`  
Surface light: `#F9FAFB` · Surface dark: `#111827`

---

## Typography Hierarchy

`h1 → h4` for headings · `bodyLarge / bodyMedium / bodySmall` for content · `labelMedium / labelSmall` for chips and badges · `button()` for button text

All accept an `isDark` parameter — no hardcoded colors inside text styles.

---

## Dark Mode

Full dark mode support from day one. Every screen uses `isDark ? AppColors.*Dark : AppColors.*Light` tokens. Toggle available in Student and Teacher profile screens. Theme preference persistence coming in V2 (saved to Supabase profile).

---

## Spacing Scale

`xs=4 · sm=8 · md=12 · lg=16 · xl=20 · xxl=24 · xxxl=32 · huge=48`  
Screen padding: `16px` · Button height: `52px` (exceeds 48dp touch target)

---

## Visual Hierarchy

**Primary actions:** Start Exam, Create Exam, Publish, Submit  
**Secondary actions:** View Details, Edit, Review  
**Danger:** Delete, Close Exam, Submit confirmation

---

## Exam Taking UX
Minimal distractions. Priority order:
1. Question text
2. Answer options
3. Progress indicator (X of Y)
4. Navigation (prev/next/jump)
5. Timer

---

## Teacher UX
At a glance, teacher should know:
- What exams they have and which are live
- How many students attempted
- What the scores look like
- How to create a new exam (always visible via FAB)

---

## Accessibility
- All `IconButton`s have `tooltip`
- Touch targets ≥ 48dp throughout (Material default)
- Text uses theme colors — contrast ≥ 4.5:1 (WCAG AA)
- Expanded/maxLines used in all list contexts — no overflow

---

## Responsive Design
- All screens use `ListView` / `SingleChildScrollView` — scrolls on small viewports
- No fixed-width containers that would overflow on narrow screens
- Horizontally scrollable question navigator grid on exam-taking screen
