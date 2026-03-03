# ARCH-007 — Cursor Pagination (transactions)

## 1) Контракт

`txList(tripId, limit, cursor)` →

* `items`: транзакции
* `meta.nextCursor`: строка или null

## 2) Сортировка

* `ORDER BY occurred_at DESC, id DESC`

## 3) Cursor формат (opaque)

Cursor хранит "последнюю" запись страницы:

* `occurred_at` + `id` (tie-breaker)

Внешне это opaque string (base64), клиент не парсит — просто хранит/передаёт назад.
