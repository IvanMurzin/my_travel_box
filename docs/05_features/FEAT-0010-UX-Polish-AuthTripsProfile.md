## Документ: `docs/05_features/FEAT-0009-UX-Polish-AuthTripsProfile.md`

# FEAT-0009 — UX/UI переработка (Auth + Trips tabs + Profile) после “кривого” Codex UI

## TL;DR

Полностью привести **Login / Signup / Trips tab / Current tab / Profile** к:

* премиум-финтех стилю (строго, чисто, аккуратно)
* UX по `FLOW-000..005` без дубликатов и странных экранов
* консистентным DS-паттернам (только DS* компоненты и токены)
* адекватному поведению с клавиатурой (ничего не “уезжает” как попало)

---

## Scope

### In

1. `LoginPage` и `SignupPage` — **полная переделка layout + кнопок OAuth + keyboard UX**
2. `TripsListPage` — переработка **архивного фильтра/toggle**
3. `DSBottomNav` + `Current tab` — **disable таба Current**, если нет путешествий
4. `ProfilePage` — **полная переделка структуры**, секции, иконки, компактные селекторы theme/locale, join section
5. Кнопки `Logout` и `Delete account` — **ghost стиль**, не “кричащие”

### Out

* изменение бизнес-логики/контрактов
* любые новые зависимости

---

## Hard constraints

* Никаких новых зависимостей
* Без комментариев в коде
* Без widget-функций (каждый виджет = класс в отдельном файле)
* В фичах запрещены сырые `Color/TextStyle/EdgeInsets/Duration/BorderRadius`
* UI только из DS* (и токенов внутри core_ui)

---

## DS изменения (минимальные, но обязательные для качественного UI)

### 1) `DSButton`: leading icon

Чтобы Google/Apple выглядели нормально и одинаково:

* добавить в `DSButton` параметры:

  * `IconData? leadingIcon`
  * `IconData? trailingIcon` (опционально)
* отрисовка иконки строго токенами: размер/spacing из `DSTokens`

### 2) `DSButtonVariant.destructiveGhost`

Потому что ты хочешь “Удалить аккаунт” не как красную сирену:

* новый variant: `destructiveGhost`

  * background: transparent
  * text/icon color: `DSColors.error`
  * без glow
  * hover/pressed: лёгкая `error` alpha подложка

### 3) `DSSelectField` + выбор в bottom sheet: компактные элементы

Для theme/locale dropdown:

* использовать `DSBottomSheet` + список **компактных** `DSListItem`
* запретить “огромные карточки” внутри dropdown

### 4) Keyboard UX (в рамках DSScaffold)

На auth-экранах:

* `DSScaffold` должен уметь принимать `resizeToAvoidBottomInset` (bool) **или** иметь режим `avoidKeyboard=false`
* Реализация в `DSScaffold`: прокинуть в базовый `Scaffold(resizeToAvoidBottomInset: ...)`

---

## Экран 1: Login (полная переделка)

### Цель

Убрать “карточку по центру, которая уезжает при клавиатуре”. Сделать полноэкранный, премиумный, стабильный layout.

### Layout (канон)

`DSScaffold(resizeToAvoidBottomInset: false)` + `SafeArea`

Контент:

1. **Header зона (hero)** сверху, фиксированная по высоте (примерно 180–220dp):

   * название продукта: `Travel Spends`
   * короткий subtitle: “Учет расходов в путешествиях”
   * фон: мягкий hero-градиент (очень слабый), без glass

2. **Form зона** ниже:

   * не “плавающая карточка посередине”
   * ширина: на весь экран с горизонтальным padding `xl`
   * можно обернуть в `DSCard(standard)` но **встроенно**, как секция, без ощущения “одной карточки по центру”

3. Поля:

   * Email
   * Password

4. Primary: `Войти`

5. OAuth:

   * заголовок-разделитель (текстом): “Или”
   * `DSButton.secondary(leadingIcon: googleIcon, text: "Google")`
   * `DSButton.secondary(leadingIcon: appleIcon, text: "Apple")`

6. Link снизу: `Нет аккаунта? Создать` (ghost/text)

### Keyboard поведение (жёстко фиксируем)

* Экран **не должен “уезжать целиком”**
* При открытии клавиатуры:

  * форма становится скроллируемой (SingleChildScrollView)
  * нижний padding контента = `MediaQuery.viewInsets.bottom` (через `AnimatedPadding`), чтобы кнопки не перекрывались
* По тапу вне поля — закрываем клавиатуру (GestureDetector)

---

## Экран 2: Signup (полная переделка)

Повторяет Login стиль один-в-один (чтобы ощущалось цельно), отличия:

* поля: Name, Email, Password
* primary: `Создать аккаунт`
* link: `Уже есть аккаунт? Войти`
* OAuth кнопки такие же, как в login (отдельно, не “внутри одной кнопки”)

Keyboard правила те же.

---

## Trips tab: переработка архивного фильтра

### Проблема

Сейчас “показать архивные” выглядит отцентрированным и уродливо.

### Новый канон

На `TripsListPage`:

* AppBar: `Мои путешествия`
* Actions:

  * `+` (create)
  * `code` (join)
* Под AppBar (в body, не в центре):

  * **левая выровненная** строка с компактным контролом:

    * либо `DSChip` toggle “Архивные”
    * либо `DSListItem`-строка “Показать архивные” с trailing switch (предпочтительнее аккуратный switch-паттерн)

Правила:

* Не центрировать
* Не делать огромные паддинги
* Если архивных нет — toggle всё равно доступен, но список пустой (empty state для архивных)

---

## Current tab: disable если нет trips

### Проблема

Сейчас Current и Trips показывают одинаковый empty → выглядит как дубль.

### Новый канон

* Если у пользователя **нет ни одной поездки**:

  * таб **Current disabled**
  * при нажатии ничего не происходит (или максимум лёгкий snackbar “Сначала создайте путешествие” — но без навигации)
  * пользователь работает только через Trips tab (создать/присоединиться) и Profile tab

* Как только появляется хотя бы одно путешествие и есть activeTrip:

  * Current tab становится enabled и ведет в active trip

Технически:

* `DSBottomNavItem` должен поддерживать `isEnabled` + визуально снижать opacity для disabled.

---

## Profile: полная переработка UI

### Цель

Сделать “как продукт”, а не “карточка с огромными текстами Имя/Email”.

### Структура ProfilePage (канон)

`DSScaffold` + `DSAppBar("Профиль")`

#### 1) Header card (пользователь)

`DSCard` с `DSListItem`:

* leading: круглый pseudo-avatar (буква имени)
* title: имя (body/h2)
* subtitle: email (caption/secondary)
* trailing: иконка редактирования имени (опционально, можно позже)

#### 2) Секция “Настройки”

Отдельный `DSCard` со списком `DSListItem`:

* Theme:

  * leading icon: palette/dark_mode
  * title: “Тема”
  * trailing: текущий выбор (“Системная”/“Тёмная”/“Светлая”) + chevron
  * onTap → `ThemePickerBottomSheet`
* Locale:

  * leading icon: language
  * title: “Язык”
  * trailing: текущий выбор (“Системный”/“Русский”/...) + chevron
  * onTap → `LocalePickerBottomSheet`

#### 3) Секция “Путешествия”

Отдельный `DSCard`:

* `Присоединиться по коду` (leading: link/qr icon)
* onTap → `JoinTripSheet` (уже есть)
* (создание можно оставить как вторую строку, но если это дублирует Trips таб — не обязательно)

#### 4) Секция “Аккаунт”

Отдельный `DSCard`:

* `DSButton.ghost("Выйти")`
* `DSButton.destructiveGhost("Удалить аккаунт")`
* Delete всегда через confirm dialog

### Picker UI для Theme/Locale (фиксируем)

Вместо огромных “карточек”:

* `DSBottomSheet` с:

  * заголовком
  * (опционально) поиском для locale если языков станет много
  * списком **компактных** `DSListItem` (одинаковая высота, нормальный padding)
  * выбранный элемент отмечается чек-иконкой справа, без огромных контейнеров

---

## Текст и микрокопи (коротко и строго)

* Login title: “Вход”
* Signup title: “Создать аккаунт”
* OAuth разделитель: “Или”
* Current empty: “Создайте путешествие или присоединитесь по коду.”
* Profile секции: “Настройки”, “Путешествия”, “Аккаунт”

---

## Acceptance Criteria (DoD)

1. Login/Signup больше не выглядят как “карточка по центру”, layout полноэкранный и стабильный
2. При открытии клавиатуры:

   * контент не прыгает неадекватно
   * кнопки не перекрываются клавиатурой
3. OAuth кнопки отдельные, аккуратные, с иконками
4. Trips archive toggle больше не центрирован, выглядит компактно и логично
5. Current tab disabled при отсутствии trips (нет дубля empty state)
6. Profile выглядит как продукт:

   * header с pseudo-avatar, имя, email
   * секции с иконками
   * theme/locale picker компактные
   * join отдельной секцией
7. Logout и Delete account — ghost (delete — destructiveGhost) и не “кричат”
8. Нет сырых UI значений вне `lib/core_ui/**`

---

## Файлы, которые точно трогаем (ориентир)

* `lib/presentation/auth/page/login_page.dart`
* `lib/presentation/auth/page/signup_page.dart`
* `lib/presentation/trips/page/trips_list_page.dart`
* `lib/core_ui/components/ds_bottom_nav.dart` (disabled item support)
* `lib/presentation/current/page/current_page.dart` (logic: disabled tab handled by nav)
* `lib/presentation/profile/page/profile_page.dart`
* `lib/presentation/profile/widget/*` (header/sections/pickers)
* `lib/core_ui/components/ds_button.dart` (leading icon + destructiveGhost)
* `lib/core_ui/components/ds_scaffold.dart` (resizeToAvoidBottomInset support)
