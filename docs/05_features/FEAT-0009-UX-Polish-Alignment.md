
# FEAT-0009 — UX/UI Polish + User Flow Alignment (fix Codex UI)

## TL;DR

Переработать текущий UI, чтобы:

* **полностью соответствовал user flow** (`FLOW-000..005`)
* выглядел **премиум-финтех** (строго, чисто, “дорого”)
* был **интуитивным**: правильная иерархия действий, понятные пустые состояния, консистентные элементы
* не было “рандомных” виджетов/стилей — только DS* и токены

Это фича “design QA + refactor pass”: агент берёт этот документ и приводит UI к каноническому виду.

---

## Dependencies

* DES-000..004 (visual style, tokens, components, motion, composition rules)
* FLOW-000..005 (канонический user flow)
* FEAT-0001..0008 (все основные фичи реализованы)

---

## Goals

1. **Consistency**: одинаковые паттерны по всему приложению (карточки, списки, кнопки, шиты).
2. **Clarity**: пользователь всегда понимает “что здесь делать” (особенно empty/error).
3. **Correctness**: UI = userflow (entry points, действия, куда ведёт).
4. **Premium feel**: правильная визуальная иерархия и умеренная motion. Material кнопочная иерархия и уровни акцента должны быть корректными. ([Material Design][1])
5. **No DS violations**: никаких “сырых” `Color/TextStyle/EdgeInsets/Duration` в фичах.

---

## Non-goals

* Переписывать дизайн-систему (DS) с нуля
* Добавлять новые зависимости (графики/анимации/иконки)
* Менять бизнес-логику и API (только UI/UX и wiring по flow)

---

## Design & UX Principles (rules for this pass)

Опираемся на:

* Material 3 иерархию кнопок (primary vs secondary vs text). ([Material Design][1])
* Material motion: fade/fade-through там, где элементы “не связаны напрямую”. ([Android Developers][2])
* Nielsen heuristics: консистентность, предотвращение ошибок, ясные статусы, минимализм. ([Nielsen Norman Group][3])

---

## Deliverables

### A) UI Canon (обязательные паттерны)

Агент должен привести все экраны к этим паттернам:

1. **Screen skeleton**

* Каждый экран: `DSScaffold` + `DSAppBar`
* Внутри: **один главный смысловой блок** сверху (title/summary), ниже контент

2. **Primary action policy**

* На экране максимум **1 primary action** (DSButton.primary)
* Остальные: secondary/ghost/text
  (в пустых состояниях допускается 2 CTA, но только один primary)

3. **Empty state policy**

* Всегда `DSEmptyState(icon, title, description, actions)`
* Текст короткий и “что делать дальше”
* Для Current empty: ровно 2 CTA (Create / Join) — как в flow

4. **List policy**

* Списки: `DSCard` + `DSListItem`, одинаковые паддинги
* Trailing суммы выровнены и читаемы, без лишней декоративщины

5. **Bottom sheet policy**

* Все формы/пикеры/контекстные меню — `DSBottomSheet`
* Заголовок сверху, затем контент, кнопка primary внизу

---

## B) Flow Alignment Checklist (must pass)

Агент обязан пройтись по пунктам и исправить расхождения:

### Auth

* Login экран: email/password + Google + Apple + ссылка на signup (и обратно)
* Нет reset password (и не должно быть “лишних” кнопок)

### Current tab

* Если activeTrip отсутствует / нет trips → **empty state с 2 CTA**: Create, Join
* Если activeTrip есть → открывается TripView активного

### Trips list

* Показ карточек trips (с total, датами)
* Toggle “Показать архивные”
* Long press → меню действий (open/make active/archive/delete)
* Entry point Join также доступен отсюда (кнопка в appbar или empty state)

### Trip view

* Header: total spent + кнопка Add transaction в контенте
* Tabs: Transactions / Analytics
* Settings (appbar action)
* Invite/Members (appbar action)

### Transactions

* Add/Edit — bottom sheet
* Long press tx — контекстное меню edit/delete
* Cursor pagination + load more states
* Month grouping секциями

### Analytics

* Period chips (7d/30d/all/custom)
* Breakdown список категорий + сумма + %
* Tap category → sheet со списком транзакций этой категории

### Profile

* email, name
* theme: system default + выбрать
* locale: system default + выбрать
* join by code
* logout
* delete account confirm modal

---

## Screen-by-screen Canon Spec (what “good” looks like)

### 1) Login

* AppBar: title “Вход”
* Body (центрировано, но с воздухом):

  * Email field
  * Password field
  * Primary: “Войти”
  * Secondary/ghost: “Google”, “Apple”
  * Text link: “Нет аккаунта? Создать”
* Ошибки: коротко, рядом с формой + snackbar

### 2) Signup

* AppBar: “Создать аккаунт”
* Fields: Name, Email, Password
* Primary: “Создать”
* Secondary/ghost: “Google”, “Apple”
* Link: “Уже есть аккаунт? Войти”

### 3) Current Empty

* DSEmptyState:

  * title: “Нет активного путешествия”
  * description: “Создайте новое или присоединитесь по коду.”
  * actions:

    * Primary: “Создать путешествие”
    * Secondary: “Присоединиться”

### 4) Trips List

* AppBar: “Мои путешествия”
* Actions:

  * “+” (create)
  * “код” (join) или join в overflow/secondary кнопка
* Toggle “Показать архивные” (DSChip/DSSelect) прямо под appbar
* Каждая карточка:

  * title: Trip name
  * subtitle: dates (если есть) иначе “Без дат”
  * trailing: `totalSpent currency`
  * small marker если trip active (например “Активное” caption)
* Long press: bottom sheet с действиями

### 5) Trip View

* AppBar:

  * title trip.name
  * actions: settings, invite/members
* Header card:

  * label: “Потрачено”
  * big number (display)
  * currency code рядом
* CTA:

  * DSButton.primary: “Добавить транзакцию”
* Tabs:

  * Transactions / Analytics
* Empty tx:

  * в Transactions — empty state “Добавьте первую транзакцию”
  * в Analytics — пустое состояние “Пока нет данных”

### 6) Create Trip Sheet

* Title: “Новое путешествие”
* Fields:

  * Name (required)
  * Currency (select via CurrencyPicker)
  * Dates (optional)
  * Description (optional)
* Primary: “Создать”
* После success: закрыть sheet → перейти в Trip View активного

### 7) Join Trip Sheet

* Title: “Присоединиться”
* Field: Code
* Primary: “Присоединиться”
* Error: “Неверный код” / “Вы уже участник” (и кнопка “Открыть”)

### 8) Trip Settings

* Поля редактирования + Primary “Сохранить”
* Без “unsaved changes confirm”

### 9) Invite/Members

* Код в DSCard:

  * код крупно + кнопка “Копировать”
* Список участников (DSListItem)
* Bottom destructive: “Покинуть путешествие” (confirm)

### 10) Add/Edit Transaction Sheet

* Title: “Новая транзакция” / “Редактировать”
* Fields:

  * Title (required)
  * Amount (required)
  * Currency (select)
  * Date (picker)
  * Category (required)
  * Author (select: members + “Совместно”)
  * Description (optional)
* Primary: “Сохранить”
* Delete — только через long press/context menu (чтобы не перегружать форму)

### 11) Pickers (Currency/Category/Author)

* `DSBottomSheet` + `DSTextField.search` + список
* Currency сортировка `rank asc`
* Category сортировка `sort_order asc`

### 12) Analytics Tab

* Period chips: 7д / 30д / Всё / Кастом
* Total card
* Breakdown list:

  * Category name
  * trailing: amount + percent
  * simple bar (без библиотек)
* Tap row → Category transactions sheet (filtered tx_list)

---

## Motion rules (polish)

* Sheet open/close: fade + slide (коротко, без “пружинок”) ([Material Design][4])
* Tab switch: fade-through (без дерготни) ([Android Developers][2])
* List insertion/removal: лёгкий fade/size (не stagger на 20 элементов)

---

## Implementation Checklist (agent tasks)

1. **Audit pass**

* Пройти по всем экранам и составить список:

  * где flow не совпадает
  * где DS нарушен
  * где есть “лишние” элементы/кнопки/непонятные подписи

2. **Refactor pass**

* Привести layout к Canon Spec (выше)
* Удалить “креативные” элементы Codex (рандомные тени, странные кнопки, странные spacing)
* Везде заменить на DS* (кнопки, карточки, поля, шиты)

3. **Copy pass**

* Тексты короткие, строгие, без технического мусора
* Одинаковые названия действий по всему приложению (“Создать”, “Сохранить”, “Удалить”, “Покинуть”)

4. **States pass**

* На всех async экранах: loading/empty/error/retry
* Errors: понятное сообщение + “Повторить”

5. **No-raw enforcement**

* В `lib/presentation/**` не должно быть:

  * `Color(` `TextStyle(` `EdgeInsets` `BorderRadius` `Duration`
* Всё только через DS

---

## Acceptance Criteria (DoD)

1. UI совпадает с FLOW-000..005 по всем переходам и действиям.
2. На каждом экране:

   * один primary action максимум (кроме empty state с двумя CTA)
   * нет визуального шума, элементы выровнены
3. Все формы/пикеры/контекстные меню — через DSBottomSheet.
4. Нет сырых стилей вне `lib/core_ui/**`.
5. Микрокопи консистентны и понятны.
6. Приложение визуально выглядит “премиум”: единые карточки, единые отступы, корректная иерархия кнопок. ([Material Design][1])
7. Motion аккуратный и не мешает.

