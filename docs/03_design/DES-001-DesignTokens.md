# DES-001 — Design Tokens (Flutter, lib/core_ui)

## 0) Принципы

* **Жёсткий запрет** использования "сырых" значений в фичах:

  * нельзя напрямую `Color(...)`, `TextStyle(...)`, `EdgeInsets(...)`, `BorderRadius(...)`, `Duration(...)`
* Всё через:

  * `DSTokens.*` (константы/ThemeExtension),
  * `DS*` компоненты.

## 1) Структура токенов в коде

Рекомендуемая структура (папки):

* `lib/core_ui/tokens/`

  * `ds_tokens.dart` (единая точка входа)
  * `ds_colors.dart`
  * `ds_gradients.dart`
  * `ds_typography.dart`
  * `ds_spacing.dart`
  * `ds_radii.dart`
  * `ds_elevation.dart` (тени/glow)
  * `ds_motion.dart`
* `lib/core_ui/theme/`

  * `ds_theme.dart` (ThemeData сборка)
  * `ds_theme_ext.dart` (ThemeExtension если нужно)
* `lib/core_ui/components/` (DSButton, DSAppBar, …)

## 2) Цветовые семантики (не конкретные значения)

В коде токены должны быть **семантическими**, а не "blue500".
Минимальный набор:

### Background / Surface

* `DSColors.bgBase` — самый тёмный фон
* `DSColors.bgElevated` — фон поверхностей/экранных блоков
* `DSColors.surface` — карточки/листы
* `DSColors.borderSubtle` — границы/разделители

### Text

* `DSColors.textPrimary`
* `DSColors.textSecondary`
* `DSColors.textTertiary`
* `DSColors.textOnAccent`

### Accent (2 primary)

* `DSColors.accentA`
* `DSColors.accentB`
* `DSColors.accentMuted` (для selected bg/chips)
* `DSColors.accentBorder` (если нужен контур)

### State colors

* `DSColors.success`
* `DSColors.warning`
* `DSColors.error`
* `DSColors.info`

### Components

* `DSColors.buttonSecondaryBg`
* `DSColors.buttonGhostFg`
* `DSColors.navInactive`
* `DSColors.navActive`

> Конкретные HEX значения фиксируем в Feat-1 при реализации DS, но в доке важно: **семантика и строгий набор**.

## 3) Градиенты

* `DSGradients.primary` = blend(`accentA` → `accentB`)
* `DSGradients.primaryReversed` = `accentB` → `accentA`
* `DSGradients.hero` = более мягкий фоновой градиент для top-area (опционально)

Правило:

* Primary gradient используется на `DSButton.primary`, selected chip/tab underline/indicator и hero-highlight.

## 4) Типографика (Roboto)

Определяем фиксированный набор стилей:

* `DSTypography.display` — большие числа (итог)
* `DSTypography.h1` — заголовок экрана
* `DSTypography.h2` — заголовок секции
* `DSTypography.body` — основной текст
* `DSTypography.bodyMuted` — вторичный текст
* `DSTypography.caption` — подписи/лейблы
* `DSTypography.button` — текст кнопок

Правила:

* Для денежных значений не используем tabular numbers (как ты решил).
* Тон: строгий, без "игровых" начертаний.

## 5) Spacing (4-pt scale)

`DSSpacing`:

* `xs=4`, `s=8`, `m=12`, `l=16`, `xl=24`, `2xl=32`, `3xl=40` (если понадобится)
  Правило:
* В фичах **нельзя** `EdgeInsets.all(16)` — только `DSSpacing.l` через DS helpers.

## 6) Радиусы

`DSRadii`:

* `s=10` (chips/small)
* `m=14` (cards/buttons)
* `l=18` (bottom sheets/containers)
  Правило:
* У карточек и кнопок по умолчанию `m`.

## 7) Elevation / Shadows / Glow

* Обычные поверхности: мягкая тень или вообще без тени (решим в реализации).
* Glow токены:

  * `DSEffects.glowPrimary` (используется **только** в primary CTA и selected)
  * `DSEffects.glowNone`

Glow всегда привязан к акценту (gradient-based), но **не применяется** на error/destructive.

## 8) Motion tokens

`DSMotion`:

* Durations:

  * `fast=120ms`
  * `base=180ms`
  * `slow=240ms`
* Curves:

  * `standard` (например easeOutCubic)
  * `emphasized` (для sheet open)

Правило:

* Только fade/slide/scale/opacity.
* Count-up для чисел **не используем**.
