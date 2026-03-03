## Документ: `docs/05_features/FEAT-0001-DesignSystem.md`

# FEAT-0001 — Design System (core_ui) для Travel Spends

## TL;DR

Реализовать дизайн-систему в `lib/core_ui/` для Flutter (Android MVP).
Все компоненты имеют префикс `DS` (`DSButton`, `DSAppBar` …).
Фичи не имеют права использовать “сырые” стили (цвета/отступы/тайминги) — только токены и DS-компоненты.

## Цели

1. Дать проекту **единый премиум-финтех визуальный язык** (dark-first, градиентные акценты, glow только в primary CTA/selected).
2. Создать **набор DS-компонентов** и токенов, чтобы любые будущие экраны собирались “как из LEGO”.
3. Добавить **DS Preview Page** для визуальной проверки компонентов.

## Constraints (обязательные)

* Не добавлять зависимости.
* Не писать комментарии в коде.
* Не делать widget-функции — каждый виджет отдельным классом/файлом.
* DS код не должен импортировать `domain/data/presentation`.
* В фичах запрещено напрямую использовать: `Color(...)`, `TextStyle(...)`, `EdgeInsets(...)`, `BorderRadius(...)`, `Duration(...)`.
  (Допускается только внутри `lib/core_ui/**`.)

## Место в репозитории

* Все токены и компоненты живут в: `lib/core_ui/`
* Экспорт наружу через barrel: `lib/core_ui/core_ui.dart`

## Обязательные файлы и структура

Создать/обновить:

### Barrel

* `lib/core_ui/core_ui.dart` — экспортирует theme, tokens, components, preview.

### Tokens

* `lib/core_ui/tokens/ds_tokens.dart` — единая точка доступа `DSTokens.of(context)`
* `lib/core_ui/tokens/ds_colors.dart`
* `lib/core_ui/tokens/ds_gradients.dart`
* `lib/core_ui/tokens/ds_typography.dart`
* `lib/core_ui/tokens/ds_spacing.dart`
* `lib/core_ui/tokens/ds_radii.dart`
* `lib/core_ui/tokens/ds_effects.dart`
* `lib/core_ui/tokens/ds_motion.dart`

### Theme

* `lib/core_ui/theme/ds_theme.dart` — `ThemeData` (dark-first) + light theme (может быть базовой)
* `lib/core_ui/theme/ds_theme_mode.dart` — enum/system default (пока просто структура)

### Components (каждый в отдельном файле)

* `lib/core_ui/components/ds_scaffold.dart` → `DSScaffold`
* `lib/core_ui/components/ds_app_bar.dart` → `DSAppBar`
* `lib/core_ui/components/ds_bottom_nav.dart` → `DSBottomNav`, `DSBottomNavItem`
* `lib/core_ui/components/ds_button.dart` → `DSButton`, `DSButtonVariant`
* `lib/core_ui/components/ds_icon_button.dart` → `DSIconButton`
* `lib/core_ui/components/ds_card.dart` → `DSCard`, `DSCardVariant`
* `lib/core_ui/components/ds_list_item.dart` → `DSListItem`
* `lib/core_ui/components/ds_text_field.dart` → `DSTextField`
* `lib/core_ui/components/ds_select_field.dart` → `DSSelectField`
* `lib/core_ui/components/ds_bottom_sheet.dart` → `DSBottomSheet`
* `lib/core_ui/components/ds_chip.dart` → `DSChip`
* `lib/core_ui/components/ds_tab_bar.dart` → `DSTabBar` (2 tabs внутри Trip View)
* `lib/core_ui/components/ds_snackbar.dart` → `DSSnackbar`
* `lib/core_ui/components/ds_dialog.dart` → `DSDialog`
* `lib/core_ui/components/ds_empty_state.dart` → `DSEmptyState`
* `lib/core_ui/components/ds_loading.dart` → `DSLoading` (spinner + simple skeleton опционально)

### Preview

* `lib/core_ui/preview/ds_preview_page.dart` → `DSPreviewPage`

## Visual Style (фиксируем конкретные значения токенов)

Стиль: Premium fintech, dark-first, строгий текст, воздух, 2 акцента, glow только в primary/selected.

### Цвета (Dark)

Использовать эти exact значения:

**Background / Surface**

* `bgBase`: `#070B14`
* `bgElevated`: `#0B1020`
* `surface`: `#0F1730`
* `surfaceAlt`: `#121C38`
* `borderSubtle`: `#1AFFFFFF` (10% белого)
* `divider`: `#14FFFFFF` (8% белого)

**Text**

* `textPrimary`: `#EAF0FF`
* `textSecondary`: `#B9C4E2`
* `textTertiary`: `#7E8AB0`
* `textOnAccent`: `#0A0E1A`

**Accents (2 primary)**

* `accentA`: `#4DA3FF`
* `accentB`: `#B54DFF`
* `accentMuted`: `#1F4DA3FF` (пример: 12% accentA)

**States**

* `success`: `#3DDB8B`
* `warning`: `#FFB020`
* `error`: `#FF4D6D`
* `info`: `#3DA7FF`

### Градиенты

* `primary`: Linear `accentA → accentB` (угол слева-сверху → справа-снизу)
* `primaryReversed`: `accentB → accentA`
* `hero`: мягкий фоновой градиент (очень слабый, alpha ~8–12%) поверх `bgBase` в верхней зоне экрана (опционально включаем параметром у `DSScaffold`)

### Glow (строго ограничен)

Glow — это **набор BoxShadow** вокруг primary элементов:

* Цвет: `accentA` и `accentB` с alpha ~22–28%
* Blur: 24–36
* Spread: 0–2

Разрешён только:

* `DSButton.primary`
* `DSChip.selected`
* (опционально) активная иконка bottom nav — но очень слабо (предпочтительно без glow)

### Типографика (Roboto, строгая)

Задать scale:

* `display`: 32, weight 700, letterSpacing -0.2 (для total)
* `h1`: 22, weight 700
* `h2`: 18, weight 700
* `body`: 16, weight 400
* `bodyMuted`: 16, weight 400, color secondary
* `caption`: 13, weight 400
* `button`: 15, weight 600

### Spacing (4pt)

* xs 4, s 8, m 12, l 16, xl 24, x2l 32, x3l 40

### Radii (умеренные)

* s 10 (chips/small)
* m 14 (cards/buttons)
* l 18 (bottom sheets/containers)

### Motion tokens

* fast 120ms
* base 180ms
* slow 240ms
  Curves:
* standard: easeOutCubic
* emphasized: easeOutQuart

Reduce motion — не поддерживаем (не делаем отдельной логики).

## Component Specs (однозначно)

### DSScaffold

* По умолчанию фон `bgBase`.
* Опционально включает `hero` градиент в верхней части (высота ~240dp) через параметр `heroBackground`.
* Контентные отступы по умолчанию: horizontal = `xl`, top = `l`, bottom = `l` (если не перекрыто safe area).
* Принимает `appBar`, `body`, `bottomNavigationBar`.

### DSAppBar

* Высота стандартная Material.
* Title style = `h1`.
* Actions: `DSIconButton`.
* Фон: прозрачный или `bgBase` (фиксировать как `bgBase` без elevation).

### DSBottomNav

* Принимает список `DSBottomNavItem(icon, label)`.
* Active: цвет `navActive = textPrimary`
* Inactive: `navInactive = textTertiary`
* Без сильного glow.
* Высота и паддинги фиксированы токенами.

### DSButton

Variants:

* `primary`: gradient `primary` + glow, текст `textOnAccent`
* `secondary`: `surfaceAlt`, border `borderSubtle`, текст `textPrimary`
* `ghost`: transparent, текст `textPrimary`
* `destructive`: solid `error`, текст `textOnAccent`, без glow

States:

* disabled: opacity 0.45, без glow
* loading: внутри кнопки `DSLoading` маленький

Размеры:

* height 52dp
* horizontal padding: `xl`
* radius: `m`

### DSIconButton

* Hit area минимум 44dp.
* Варианты: standard/ghost/destructive (цвета семантические).

### DSCard

* `standard`: bg `surface`, radius `m`, border `borderSubtle`
* `highlight`: `surfaceAlt` + тонкий gradient underline (очень мягко, без glow)

Padding:

* default внутри: `xl` (или слот “contentPadding”)

### DSListItem

Слоты:

* leading (иконка/аватар)
* title (h2/body)
* subtitle (caption/bodyMuted)
* trailing (amount/chevron)

Использование:

* карточка путешествия
* строка транзакции

### DSTextField

* Вариант `search` имеет leading icon search, placeholder в `textTertiary`
* Border: `borderSubtle`
* Focus: тонкая подсветка accentMuted (без glow)

### DSSelectField

* Это read-only поле, которое открывает bottom sheet picker
* Имеет chevron icon trailing

### DSBottomSheet

* Единый контейнер:

  * drag handle
  * title
  * optional search slot
  * body list/content
* Radius top: `l`
* Background: `bgElevated`

### DSChip

* unselected: bg `surface`, border `borderSubtle`, text secondary
* selected: bg `accentMuted`, text primary, допускается слабый glow (очень мягкий)

### DSTabBar

* Минималистичный 2-tab bar
* Selected indicator: тонкий gradient line (primary gradient)

### DSSnackbar / DSDialog

* Единый стиль
* Confirm modal для destructive действий: кнопки `secondary` + `destructive`

### DSEmptyState

* Иконка Material Symbols + title + description + 1–2 DSButton.

### DSLoading

* Spinner по умолчанию (CircularProgressIndicator адаптировать по цвету токенов).
* Skeleton можно отложить, но компонент оставить с API для расширения.

## Preview Page

`DSPreviewPage` должен показывать:

* типографику (все стили)
* кнопки (все варианты + disabled/loading)
* text fields (default/search/error)
* cards/list items
* chips + tab bar
* bottom sheet demo (кнопка “Open sheet”)
* empty state
* snackbar/dialog demo

Preview не должен импортировать фичи.

## Интеграция в приложение (минимально)

* В корневом `MaterialApp` использовать `DSTheme.darkTheme` (и добавить light как запасной).
* По умолчанию `themeMode: ThemeMode.dark` (dark-first).

Эта интеграция считается частью Feat-1, чтобы DS реально применялась.

## Acceptance Criteria (Definition of Done)

1. Проект компилируется и запускается.
2. `lib/core_ui` содержит токены + theme + все перечисленные DS-компоненты.
3. В коде фич **нет** прямого использования `Color/TextStyle/EdgeInsets/BorderRadius/Duration`.
4. Есть `DSPreviewPage`, и она визуально отображает все компоненты.
5. `DSButton.primary` использует gradient + glow, и glow нигде больше не появляется “самопроизвольно”.
6. Никаких новых зависимостей не добавлено.
7. Каждый DS виджет — отдельный класс и файл.

## Out of Scope (Feat-1)

* Графики/диаграммы (donut/bar) — делаются в фиче аналитики.
* Advanced skeleton system.
* Reduce motion поддержка.
* Глубокая кастомизация иконок — используем Material Symbols как есть.
