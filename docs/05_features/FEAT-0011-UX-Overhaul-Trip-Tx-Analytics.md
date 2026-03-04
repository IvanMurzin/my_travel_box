# FEAT-0011 — UX/UI Overhaul (Trips + Trip View + Members + Transactions + Analytics) + формат денег + pull-to-refresh

## TL;DR

Переделать проблемные места UI/UX, которые Codex “высрал”:

* **Create Trip**: вместо bottom sheet — **отдельная страница**
* **Add/Edit Transaction**: вместо bottom sheet — **отдельная страница**
* **Все пикеры (валюта/категория/автор/тема/язык)**: **full-screen page** (не sheet), с **компактными** строками (на экран должно помещаться много элементов)
* **Trips filter**: убрать уродливую центровку, сделать нормальный, компактный (segmented “Активные/Архив”)
* **Current tab**: если trips нет — таб **disabled**, чтобы не дублировать empty на двух вкладках
* **Trip header total**: правильное выравнивание суммы и валюты (USD не “прыгает”)
* **Members/Invite**: код по центру + объяснение + copy, участники компактными карточками/строками
* **Tx list item**: справа оригинальная сумма + ниже пересчёт в валюте путешествия, слева иконка категории
* **Analytics**: обязательно **чарт** (без зависимостей), плюс компактные rows с иконкой/фоном
* **Формат денег**: по умолчанию **2 знака после запятой**, без “12 цифр”
* **Pull-to-refresh** на ключевых списках/экранах

---

## Dependencies

* FEAT-0001..FEAT-0009
* FEAT-010 (если уже начат — FEAT-0011 его расширяет/конкретизирует)

---

## Hard constraints

* Без новых зависимостей
* Без комментариев
* Без widget-функций
* Никаких сырых `Color/TextStyle/EdgeInsets/Duration/BorderRadius` в фичах (кроме `core_ui`)
* UI строго DS* + DSTokens

---

## 0) Изменения в user flow (фиксируем как новый канон)

1. **Create Trip** — отдельная страница `CreateTripPage`
2. **Add Transaction / Edit Transaction** — отдельные страницы `CreateTxPage` / `EditTxPage`
3. **Pickers** — отдельные страницы:

   * `CurrencyPickerPage`
   * `CategoryPickerPage`
   * `AuthorPickerPage`
   * `ThemePickerPage`
   * `LocalePickerPage`

Bottom sheet остаётся только для:

* контекстных меню (trip actions / tx actions)
* confirm dialogs

---

## 1) Global UX правила (must)

### 1.1 Pull-to-refresh

Должен быть на:

* Trips list
* Trip view → Transactions таб
* Trip view → Analytics таб
* Members page (опционально, но лучше да)
  Реализация: `RefreshIndicator` + `cubit.reload()` (без костылей и без cubit-в-cubit).

### 1.2 Один primary action

На каждом экране максимум один `DSButton.primary` (исключение: empty state с 2 CTA).

### 1.3 Компактные списки

Никаких “огромных карточек” в листах и пикерах.
Целевой размер строки: **56–64dp** (как нормальный list row), чтобы на экран помещалось 8–12 элементов, не 3.

---

## 2) DS / UI-Kit минимальные доработки (чтобы всё стало “как продукт”)

Эти изменения делаются в `lib/core_ui/**` (это важно, чтобы не плодить хаос в фичах).

### 2.1 `DSListItem` — compact variant

Добавить вариант:

* `DSListItemVariant.compact`
  Правила:
* фиксированная вертикальная плотность
* predictable paddings (без “padding 80”)
* trailing допускает 2 строки (column)

### 2.2 `DSPickerScaffold` (новый DS компонент)

Новый компонент (или набор):

* `DSPickerPage` (DSScaffold + DSAppBar + search + list slot)
  Чтобы все пикеры выглядели одинаково и не “как попало”.

### 2.3 `DSAmountText` + formatter (обязательно)

Добавить утиль:

* `DSMoneys.format(Decimal value, {String? currencyCode}) -> String`
  Правила форматирования:
* по умолчанию **2 знака** после запятой
* если `abs(value) < 0.01` и value != 0 → показать до **6 знаков**, но **обрезать trailing zeros**
* никогда не показывать длинные хвосты (10–12 знаков)
* всегда предотвращать overflow (текст должен влезать / сокращаться)

### 2.4 Иконки категорий (map)

В `core_ui` добавить:

* `DSCategoryIconResolver(categoryId) -> IconData`
* `DSCategoryColorResolver(categoryId) -> ColorToken` (не raw color)
  Это даст красивый leading в списках и аналитике.

---

## 3) Trips List (Мои путешествия)

### 3.1 Фильтр архивных — переделать в segmented

Вместо “убогого центрированного тумблера”:

* сразу под appbar, **слева**, `DSSegmentedTabs`/`DSChipGroup`:

  * `Активные`
  * `Архив`

Логика:

* `Активные` = includeArchived=false
* `Архив` = includeArchived=true, но UI показывает **только архивные** (не мешаем всё в одну кашу)

### 3.2 Create Trip — теперь страница

Кнопка `+` ведёт на `CreateTripPage`.

### 3.3 Trip card — компактная, информативная

`DSCard` + `DSListItem(compact)`:

* title: trip.name
* subtitle: dates (или “Без дат”)
* trailing: column

  * line1: `totalSpent original` (в валюте trip, жирнее)
  * line2: caption “Активное” если active
* long press → context menu (как было)

### 3.4 Pull-to-refresh

`RefreshIndicator` на списке.

---

## 4) Current tab — disable если нет trips

Если trips отсутствуют:

* `DSBottomNav` показывает Current как disabled
* Тап не открывает empty-экран (никаких дублей)
* Единственный entry point создать/join — Trips tab (и Profile)

Как только появился trip (create/join) и/или activeTripId:

* Current enabled и открывает активную поездку.

---

## 5) CreateTripPage (вместо sheet)

### UI структура

`DSScaffold` + `DSAppBar("Новое путешествие")`
Контент — scrollable, клавиатура не ломает layout:

* Name (required)
* Currency select (required) → `CurrencyPickerPage` (full screen)
* Dates (optional) (range)
* Description (optional)
* Primary fixed bottom button: `Создать` (желательно pinned bottom area)

### Критично по UX

* Ничего не “уезжает” при клавиатуре
* При сохранении:

  * trip **автоматически становится активным** (это требование)
  * Trips list рефрешится
  * Current начинает вести в новый active trip

### Bugfix требование (обязательное)

После `createTrip`:

* `profiles.active_trip_id` должен обновиться на сервере (если контракт таков) и **клиент должен обновить локальный activeTripId**
* Без ручного перезахода, без “рефрешни”.

---

## 6) Trip View (экран путешествия)

### 6.1 Total header: выравнивание суммы и валюты

Сделать так:

* `0.00` — крупно
* `USD` — рядом, **на baseline**, чуть меньшим размером, цвет secondary
* Никаких “USD огромный и снизу”

### 6.2 Members/Invite page — переработка

Отдельная страница (как есть), но UI:

* Секция “Код приглашения”

  * код **по центру**, крупно
  * текст-инструкция: “Отправьте код другу — он присоединится и сможет добавлять траты.”
  * кнопка `Копировать`
* Секция “Участники”

  * компактный список
  * leading: псевдо-аватар (буква)
  * title: имя
  * subtitle: “Создатель” / “Участник”
* Кнопка “Покинуть путешествие” — destructiveGhost + confirm

### 6.3 Pull-to-refresh

* на TripView: общий pull-to-refresh перезагружает totals + текущий таб (tx/analytics).

---

## 7) Transactions — страницы вместо bottom sheet

### 7.1 CreateTxPage / EditTxPage

Причина: много полей → sheet неудобен.

UI:
`DSScaffold` + `DSAppBar("Новая транзакция")` / `"Редактировать"`
Scrollable form + pinned bottom primary button `Сохранить`.

Поля:

* Title (required)
* Amount (required)
* Currency (required) → `CurrencyPickerPage` (full screen)
* Category (required) → `CategoryPickerPage` (full screen)
* DateTime (required) → **date + time**, не только date
  Реализация: `showDatePicker` + `showTimePicker`, хранить DateTime.
* Author → `AuthorPickerPage` (full screen)
* Description optional

### 7.2 CurrencyPickerPage (full screen, компактно)

Требования:

* search field сверху
* список compact rows:

  * слева: `USD`
  * справа: `United States Dollar`
  * опционально маленькая иконка валюты (если без гемора — можно убрать)
* на экран должно помещаться много строк (не 3)

### 7.3 CategoryPickerPage (full screen, компактно, красиво)

* search
* rows compact:

  * leading: иконка категории + цветной бейдж (через DSCategoryIconResolver/ColorResolver)
  * title: “Авиабилеты”
* убрать любые developer-поля типа “sort order / порядок” из UI

### 7.4 Tx list item (в trip -> transactions)

Каждая транзакция в списке:

* leading: иконка категории (цветной бейдж)
* title: tx.title
* subtitle: `Категория • dd MMM, HH:mm`
* trailing: column (right-aligned)

  * line1: `1000.00 EUR` (оригинал)
  * line2: caption `≈ 1159.00 USD` (в валюте путешествия)
    Пересчёт `≈` делаем на клиенте по текущим курсам из MetaCubit:
* amount_usd = amount * currency.usdRate
* amount_trip = amount_usd / tripCurrency.usdRate

### 7.5 Формат сумм (обязательное правило)

Везде в UI используем `DSMoneys.format(...)`:

* 2 знака обычно
* не допускаем overflow и бесконечные хвосты

### 7.6 Pull-to-refresh

На Tx list табе pull-to-refresh:

* сбрасывает cursor
* загружает первую страницу заново
* обновляет total

---

## 8) Analytics — нужен чарт (без зависимостей)

### 8.1 Chart обязателен

Сделать **donut** или **stacked bar** через `CustomPainter` (без внешних libs).

* segments = категории (можно top 6 + “Остальное”)
* цвета = из DSCategoryColorResolver

### 8.2 Analytics rows компактно + красиво

Каждая категория:

* leading: иконка категории в круге
* title: название категории
* trailing: column

  * line1: `250.00 USD`
  * line2: `20%`
* дополнительный мини-bar прогресса под строкой (тонкий)

### 8.3 Суммы и проценты форматируются

* суммы: `DSMoneys.format`
* проценты: 0–100, 0–1 знак после запятой (например 20.2%)

### 8.4 Drilldown

Тап по категории:

* открывает `CategoryTransactionsPage` или `CategoryTransactionsSheet`
  (здесь можно оставить sheet, но лучше page ради плотности и поиска)
* список транзакций фильтрованный, с infinite scroll

### 8.5 Pull-to-refresh

На Analytics табе pull-to-refresh:

* перезапрашивает агрегаты

---

## 9) Рефреш и “не обновилось active”

Это не “косметика”, это **корректность UX**.
Обязательные изменения:

* После create/join/setActive:

  * обновить `activeTripId` в state
  * обновить Trips list
  * Current tab начинает показывать корректное active trip (если enabled)

Рекомендованный механизм (без cubit-в-cubit):

* UI-level listeners (как ты и хотел) + единый `AppSessionCubit` / `AppState` (если уже есть)
* либо “после успешной мутации” просто `await reloadTrips(); await reloadMe();` с корректными стейтами

---

## Acceptance Criteria (DoD)

1. Create Trip — отдельная страница, удобно с клавиатурой, после создания trip **становится active** и UI обновляется сразу.
2. Add/Edit Transaction — отдельная страница, поля не перекрываются клавиатурой, дата — **date+time**.
3. Currency/Category/Author/Theme/Locale pickers — **full screen pages**, строки компактные, на экран помещается много элементов.
4. Trips filter — segmented (Активные/Архив), не центрированный мусор.
5. Current tab disabled если trips нет (нет дублей empty state).
6. Trip total header — аккуратно выровнен, валюта вторичным стилем, без визуального треша.
7. Members page — код по центру + объяснение, участники компактные и симпатичные.
8. Tx list item — показывает оригинальную сумму и пересчёт в валюту путешествия, всё форматируется адекватно.
9. Все суммы форматируются через один formatter: 2 знака (с адекватным исключением для очень малых значений), никаких 12 знаков.
10. Analytics содержит **чарт** (CustomPainter), плюс красивые rows с иконками/цветами.
11. Pull-to-refresh работает на Trips/Tx/Analytics.
12. Нет сырых UI значений вне `core_ui`, нет новых deps.

---

## Файлы, которые точно затронем (ориентир)

**core_ui**

* `ds_list_item.dart` (compact variant)
* `ds_picker_page.dart` (новый)
* `ds_amount_text.dart` + `money_format.dart` (новые)
* `ds_category_icons.dart` (новый resolver)

**presentation**

* `trips_list_page.dart` (filter + refresh + create route)
* `create_trip_page.dart` (новый page)
* `trip_page.dart` (header total alignment + add tx route + refresh)
* `trip_invite_page.dart` (layout)
* `create_tx_page.dart` / `edit_tx_page.dart` (новые pages)
* `currency_picker_page.dart` / `category_picker_page.dart` / `author_picker_page.dart` (новые)
* `analytics_tab.dart` + `analytics_chart.dart` (CustomPainter)
* `current_tab` + `ds_bottom_nav.dart` (disabled tab)
