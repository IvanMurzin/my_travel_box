# DES-004 — Правила композиции UI (жёстко для агентов)

## 1) Запреты (must not)

В фичах запрещено:

* использовать `Color(...)`, `TextStyle(...)`, `EdgeInsets(...)`, `BorderRadius(...)`, `Duration(...)` напрямую
* рисовать кастомные кнопки/аппбары/лист-айтемы "с нуля"
* добавлять glow где попало (glow только через DSButton.primary/selected компоненты)

## 2) Обязательное использование DS

* Каждый экран обязан быть собран через `DSScaffold`.
* AppBar только `DSAppBar`.
* Bottom nav только `DSBottomNav`.
* Любые кнопки — `DSButton`.
* Любые инпуты — `DSTextField`/`DSSelectField`.
* Любые листы — `DSListItem` внутри `DSCard` (по правилам компонента).
* Любые bottom sheets — `DSBottomSheet`.

## 3) Layout правила

* Базовый горизонтальный padding экрана: `DSSpacing.xl` (пример, точное значение задаём в DS)
* Межсекционные отступы: минимум `DSSpacing.xl`
* Touch targets: минимум 44–48dp (фиксируем в DS)

## 4) Visual consistency

* Иконки только Material Symbols
* Типографика только из `DSTypography.*`
* Цвета только из `DSColors.*`
* Градиенты только из `DSGradients.*`

## 5) Code organization (lib/core_ui)

* Все DS компоненты и токены живут в `lib/core_ui/`
* Фичи импортируют DS как публичный API (желательно через `lib/core_ui/core_ui.dart` barrel export)

---

**Статус:** Design docs закрыты на уровне, достаточном для Feat-1: Design System.

**Осталось зафиксировать (опционально):**

* какие именно иконки (Material Symbols) для 3 табов и основных действий (add/settings/invite)
* пресеты размеров текста (fontSize для display/h1/h2/body/caption)

При необходимости — добавить `DES-005-IconographyAndTypeScale.md`.
