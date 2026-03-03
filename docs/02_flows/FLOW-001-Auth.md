# FLOW-001 — Авторизация и вход в приложение

## 1) Entry points

* Первое открытие приложения (не авторизован)
* Logout из профиля

## 2) `AUTH_LOGIN` — Вход

**UI:**

* Поля: Email, Password
* Кнопки: `Войти`, `Войти через Google`, `Войти через Apple`
* Ссылка: `Нет аккаунта? Создать` → `AUTH_SIGNUP`

**Действия:**

* Submit email/password → запрос на сервер → success → `SHELL_MAIN`
* OAuth Google/Apple → success → `SHELL_MAIN`

**Ошибки:**

* Неверные данные → показать ошибку под формой
* Сеть/сервер → общий error state + "Повторить"

## 3) `AUTH_SIGNUP` — Регистрация

**UI:**

* Поля: Name, Email, Password
* Кнопки: `Создать аккаунт`, `Google`, `Apple`
* Ссылка: `Уже есть аккаунт? Войти` → `AUTH_LOGIN`

**Действия:**

* Submit → success → `SHELL_MAIN`

**Ошибки:**

* Валидация полей (email формат, password min length — точные правила зафиксируем в design/arch)
* Сеть/сервер → общий error state

## 4) Post-auth routing

После `SHELL_MAIN` всегда открываем таб **Current**:

* если нет путешествий → `CURRENT_EMPTY`
* иначе → `TRIP_VIEW` (active)
