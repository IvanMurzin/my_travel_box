# ARCH-003 — Edge Functions API (единственный публичный API)

## 0) Envelope (единый формат)

Все функции возвращают:

* `data`: payload (или null)
* `error`: `{ code, message }` (или null)
* `meta`: `{ requestId?, nextCursor?, ... }` (или null)

## 1) Auth policy

* **Все** функции требуют авторизацию **внутри функции** (платформенный verify_jwt не используем).
* Исключение: `refresh_rates` — защищена секретом (см. ARCH-005).

Почему так:

* Supabase явно рекомендует при отключённом verify_jwt реализовывать авторизацию в коде, и с новыми signing keys это становится базовым путём. ([Supabase][1])

## 2) Список функций (MVP)

### Profile/Auth

* `me` → профиль + activeTripId

### Meta

* `getCurrencies`
* `getCategories`

### Trips

* `tripsList` (с учётом archive toggle)
* `tripsCreate`
* `tripsUpdate`
* `tripsArchiveToggle`
* `tripsDelete`
* `tripsSetActive`
* `tripsJoinByCode`
* `tripsLeave`
* `tripMembers` (список участников + имена)

### Transactions (cursor paging)

* `txList` (tripId, limit, cursor) → items + nextCursor
* `txCreate`
* `txUpdate`
* `txDelete`

### Analytics (backend агрегаты)

* `txAnalytics` (tripId, from, to) → total + breakdown by category
* (опционально) `txTotals` (tripId) → totalSpent (для карточек trips list, если не включать в `tripsList`)

## 3) Реализация: Edge Function = thin controller

Принцип:

* Edge function:

  1. валидирует auth
  2. валидирует вход (zod)
  3. вызывает **RPC** (или строго ограниченный SQL) сервис-ролью
  4. отдаёт envelope

"Без особой бизнес логики", как ты хочешь.
