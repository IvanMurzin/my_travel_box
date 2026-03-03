# DES-003 — Motion Guidelines (умеренная "живость")

## 1) Принципы

* Анимация подчёркивает иерархию и переходы, не отвлекает.
* Никаких бесконечных "пульсаций".
* Никаких count-up анимаций чисел.

## 2) Разрешённые паттерны

### BottomSheet open/close

* open: fade + slideUp (DSMotion.emphasized, ~240ms)
* close: fadeOut + slideDown (~180ms)

### Tab switch (Transactions / Analytics)

* fade-through: старая вкладка fadeOut (fast) → новая fadeIn (base)

### List updates

* добавление транзакции: лёгкий fade+translateY на вставку элемента (base)
* удаление: fadeOut + collapse (fast)

### Screen transitions (между экранами)

* стандартный Material переход + лёгкая подстройка длительностей токенами (если нужно)
* без кастомных "крутилок"

## 3) Токены

* Использовать только `DSMotion.fast/base/slow` и `DSMotion.curveStandard/curveEmphasized`.
