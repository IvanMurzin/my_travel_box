# ARCH-006 — Analytics (server-side aggregates)

## 1) Почему на сервере

Чтобы:

* не тянуть все транзакции при большом объёме,
* быстро строить breakdown по категориям и периоду.

## 2) API

* `txAnalytics(tripId, from, to)` возвращает:

  * `total` (string)
  * `byCategory`: массив `{ categoryId, amount, percent }` (amount string)
  * `currencyCode`: валюта путешествия (для UI)

## 3) Как считаем

* Берём транзакции по tripId + диапазон `occurred_at`.
* Суммируем в USD через текущие курсы (MVP принцип "по текущему стейту"):

  * в SQL: `amount_num * currencies.usd_rate_num` (если храним amount_num)
* Конвертим в валюту путешествия:

  * `/ tripCurrency.usd_rate_num`
* Возвращаем string (не float), округление/форматирование — на клиенте.

Важно: это осознанный компромисс MVP — цифры могут слегка "плавать" при изменении курсов.
