# FLOW-005 — Профиль, настройки путешествия, инвайт/участники

## 1) `PROFILE` — Профиль

**Секции:**

* Account: имя, email
* Preferences:

  * Theme: `System default` + ручной выбор
  * Locale: `System default` + ручной выбор
* Trips actions:

  * `Создать путешествие` → `BS_CREATE_TRIP`
  * `Присоединиться по коду` → `BS_JOIN_TRIP`
* Account actions:

  * `Выйти` → logout → `AUTH_LOGIN`
  * `Удалить аккаунт` → confirm modal → delete → `AUTH_LOGIN`

## 2) `TRIP_SETTINGS` — Настройки путешествия

**Поля:**

* Название
* Валюта (через `BS_PICK_CURRENCY`)
* Даты (опционально)
* Описание

**Действия:**

* `Сохранить` → update trip → back to `TRIP_VIEW`
* Без подтверждения "несохранённых изменений" (как ты решил)

## 3) `TRIP_INVITE` — Код и участники

**UI:**

* Код путешествия + кнопка `Скопировать`
* Список участников (read-only)
* Кнопка `Покинуть путешествие`:

  * confirm → leave trip → удалить из списка пользователя
  * если это был active trip → выбрать новый active или `CURRENT_EMPTY`
