# DES-002 — Design System Components (DS*) for Flutter

## 0) Naming & usage rules

* Все компоненты имеют префикс **DS**: `DSButton`, `DSAppBar`, `DSTextField`, …
* Компоненты живут в `lib/core_ui/components/`.
* Компоненты обязаны принимать **варианты** (enum) и использовать токены.

## 1) Layout / Shell

### `DSScaffold`

**Назначение:** единая обёртка экрана:

* фон (`bgBase` + опциональный мягкий top gradient)
* safe areas
* стандартные отступы контента

**Параметры:**

* `appBar`, `body`, `bottomNav`, `floating`, `backgroundVariant`

### `DSAppBar`

**Варианты:**

* `standard` (title + actions)
* `centerTitle` (если нужно)

**Правила:**

* высота и padding фиксированы токенами
* иконки Material Symbols
* text styles только из `DSTypography`

### `DSBottomNav`

* 3 tabs: Trips / Current / Profile
* Активный таб: цвет `navActive` + мягкий акцент (без лишнего glow, или минимальный selected glow — решим в реализации)
* Иконки Material Symbols

## 2) Actions

### `DSButton`

**Variants:**

* `primary` (gradient + glow)
* `secondary` (solid surface)
* `ghost` (transparent)
* `destructive` (solid error, без glow)

**States:**

* enabled / disabled / loading

### `DSIconButton`

* стандартный размер hit-area
* варианты: `standard`, `ghost`, `destructive`

## 3) Inputs

### `DSTextField`

**Variants:**

* `default`
* `withIcon`
* `search` (для bottom sheet pickers)

**States:**

* normal / focused / error / disabled

### `DSSelectField`

**Назначение:** поле, которое открывает picker bottom sheet
(например Валюта, Категория, Автор)

## 4) Surfaces / Lists

### `DSCard`

**Variants:**

* `standard`
* `highlight` (редко, например summary header, без лишней "кислоты")

### `DSListItem`

**Использование:**

* карточка путешествия
* строка транзакции
* строка участника

**Слоты:**

* leading icon/avatar
* title
* subtitle
* trailing (amount, chevron, actions)

## 5) Bottom Sheets

### `DSBottomSheet`

**Правило:** все sheet в приложении визуально едины:

* drag handle
* title area
* search (если нужно)
* list area

Используется для:

* add/edit transaction
* pick currency/category/author
* join trip
* trip context menu
* tx context menu

## 6) Feedback

### `DSSnackbar`

* success/info/error стили

### `DSDialog`

* confirm modal (delete trip, delete account, leave trip)

### `DSEmptyState`

* Material icon + title + description + 1–2 CTA (DSButton)

### `DSLoading`

* spinner и/или skeleton
  (скелетон стиль — часть DS, но можно стартовать со спиннера)

## 7) Tabs / Filters

### `DSSegmentedTabs` (или `DSTabBar`)

* используется на `TRIP_VIEW` (Transactions/Analytics)
* стиль: минималистичный, с акцентным индикатором (gradient)

### `DSChip`

* selected/unselected, используется для фильтра периода

> Графики (donut/bar) — **не в DS**, реализуются в фиче аналитики (как ты решил).
