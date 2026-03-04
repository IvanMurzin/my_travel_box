import 'package:flutter/widgets.dart';

abstract final class DSLocalizer {
  static String tr(BuildContext context, String value) {
    final languageCode = Localizations.localeOf(context).languageCode;
    if (languageCode == 'ru') {
      return value;
    }

    final exact = _exact[value];
    if (exact != null) {
      return exact;
    }

    for (final pattern in _patterns) {
      final match = pattern.pattern.firstMatch(value);
      if (match == null) {
        continue;
      }
      return pattern.resolve(match);
    }

    return value;
  }

  static const Map<String, String> _exact = {
    '7д': '7d',
    '30д': '30d',
    'Всё': 'All',
    'Автор': 'Author',
    'Аккаунт удален': 'Account deleted',
    'Активно': 'Active',
    'Активное путешествие обновлено': 'Active trip updated',
    'Активные': 'Active',
    'Аналитика': 'Analytics',
    'Архив': 'Archive',
    'Архив снят': 'Unarchived',
    'Архивировать': 'Archive',
    'Базовая валюта': 'Base currency',
    'Без дат': 'No dates',
    'В архиве пока пусто': 'Archive is empty',
    'Валюта': 'Currency',
    'Введите email': 'Enter email',
    'Введите имя': 'Enter name',
    'Введите код приглашения, который вам прислали, чтобы войти в существующее путешествие.':
        'Enter the invitation code you received to join an existing trip.',
    'Введите корректный email': 'Enter a valid email',
    'Введите название 1-64 символа': 'Enter title 1-64 chars',
    'Введите пароль': 'Enter password',
    'Введите сумму больше 0': 'Enter amount greater than 0',
    'Ввести код приглашения': 'Enter invite code',
    'Войти': 'Sign in',
    'Вход': 'Sign in',
    'Вы перестанете видеть это путешествие в списке.':
        'You will no longer see this trip in the list.',
    'Вы покинули путешествие': 'You left the trip',
    'Вы присоединились к путешествию': 'You joined the trip',
    'Вы уже участник': 'Already a member',
    'Выберите автора': 'Select author',
    'Выберите базовую валюту': 'Select base currency',
    'Выберите валюту': 'Select currency',
    'Выберите дату': 'Select date',
    'Выберите дату и время': 'Select date and time',
    'Выберите категорию': 'Select category',
    'Выйти': 'Sign out',
    'Дата': 'Date',
    'Дата и время': 'Date and time',
    'Даты': 'Dates',
    'Даты не заданы': 'Dates are not set',
    'Действия': 'Actions',
    'Для этой категории нет операций в выбранном периоде.':
        'No transactions for this category in selected period.',
    'Добавить транзакцию': 'Add transaction',
    'Добавьте первую транзакцию': 'Add your first transaction',
    'Добавьте транзакции, чтобы увидеть аналитику.':
        'Add transactions to see analytics.',
    'За весь период': 'All time',
    'Закрыть': 'Close',
    'Здесь будут архивные путешествия.': 'Archived trips will appear here.',
    'Изменить имя': 'Edit name',
    'Или': 'Or',
    'Имя': 'Name',
    'Использовать язык устройства': 'Use device language',
    'Итого': 'Total',
    'Кастом': 'Custom',
    'Категория': 'Category',
    'Код приглашения': 'Invite code',
    'Код скопирован': 'Code copied',
    'Копировать': 'Copy',
    'Личное': 'Personal',
    'Максимум 64 символа': 'Maximum 64 characters',
    'Минимум 6 символов': 'Minimum 6 characters',
    'Мои путешествия': 'My trips',
    'Назад': 'Back',
    'Название': 'Title',
    'Настройки': 'Settings',
    'Настройки путешествия': 'Trip settings',
    'Не выбраны': 'Not selected',
    'Не удалось загрузить аналитику': 'Failed to load analytics',
    'Не удалось загрузить данные': 'Failed to load data',
    'Не удалось загрузить настройки': 'Failed to load settings',
    'Не удалось загрузить поездки': 'Failed to load trips',
    'Не удалось загрузить транзакции': 'Failed to load transactions',
    'Не удалось загрузить участников': 'Failed to load members',
    'Не удалось запустить приложение': 'Failed to start app',
    'Не удалось открыть путешествие': 'Failed to open trip',
    'Не удалось подключиться. Проверьте интернет и повторите.':
        'Unable to connect. Check internet and try again.',
    'Неверный код': 'Invalid code',
    'Нет аккаунта? Создать': "Don't have an account? Sign up",
    'Нет активного путешествия': 'No active trip',
    'Ничего не найдено': 'Nothing found',
    'Новая транзакция': 'New transaction',
    'Новое путешествие': 'New trip',
    'Обновить': 'Refresh',
    'Общая трата': 'Shared expense',
    'Операция уже выполняется': 'Operation is already in progress',
    'Описание (опционально)': 'Description (optional)',
    'Остальное': 'Other',
    'Открыть': 'Open',
    'Отмена': 'Cancel',
    'Отправьте код другу — он присоединится и сможет добавлять траты.':
        'Send code to your friend so they can join and add expenses.',
    'Ошибка запуска. Повторите попытку.': 'Startup error. Try again.',
    'Пароль': 'Password',
    'Повторить': 'Retry',
    'Поездки': 'Trips',
    'Поиск': 'Search',
    'Поиск категории': 'Search category',
    'Поиск по коду или названию': 'Search by code or name',
    'Поиск участника': 'Search member',
    'Пока нет данных': 'No data yet',
    'Покинуть': 'Leave',
    'Покинуть путешествие': 'Leave trip',
    'Покинуть путешествие?': 'Leave this trip?',
    'Попробуйте изменить запрос.': 'Try changing your query.',
    'Попробуйте снова': 'Try again',
    'Потрачено': 'Spent',
    'Пригласите участников по коду.': 'Invite members with a code.',
    'Присоединиться': 'Join',
    'Присоединиться по коду': 'Join by code',
    'Профиль': 'Profile',
    'Профиль будет удален без возможности восстановления.':
        'Profile will be permanently deleted.',
    'Профиль обновлен': 'Profile updated',
    'Путешествие': 'Trip',
    'Путешествие архивировано': 'Trip archived',
    'Путешествие не найдено': 'Trip not found',
    'Путешествие создано': 'Trip created',
    'Путешествие сохранено': 'Trip saved',
    'Путешествие удалено': 'Trip deleted',
    'Путешествий пока нет': 'No trips yet',
    'Разархивировать': 'Unarchive',
    'Расходы появятся здесь после добавления.':
        'Expenses will appear here after adding.',
    'Редактировать': 'Edit',
    'Русский': 'Russian',
    'Русский интерфейс': 'Russian interface',
    'Светлая': 'Light',
    'Сделать активным': 'Make active',
    'Системная': 'System',
    'Системный': 'System',
    'Следовать настройке устройства': 'Follow device settings',
    'Снижает яркость в темноте': 'Reduces brightness in dark',
    'Совместно': 'Shared',
    'Создайте поездку или присоединитесь по коду.':
        'Create a trip or join by code.',
    'Создайте путешествие или присоединитесь по коду.':
        'Create a trip or join by code.',
    'Создатель': 'Creator',
    'Создать': 'Create',
    'Создать аккаунт': 'Create account',
    'Создать путешествие': 'Create trip',
    'Сохранить': 'Save',
    'Справочники не загружены': 'Reference data is not loaded',
    'Сумма': 'Amount',
    'Текущее': 'Current',
    'Тема': 'Theme',
    'Темная': 'Dark',
    'Типы': 'Types',
    'Транзакции': 'Transactions',
    'Транзакции не найдены': 'Transactions not found',
    'Транзакция добавлена': 'Transaction added',
    'Транзакция обновлена': 'Transaction updated',
    'Транзакция удалена': 'Transaction deleted',
    'Удалить': 'Delete',
    'Удалить аккаунт': 'Delete account',
    'Удалить аккаунт?': 'Delete account?',
    'Удалить путешествие?': 'Delete trip?',
    'Удалить транзакцию?': 'Delete transaction?',
    'Уже есть аккаунт? Войти': 'Already have an account? Sign in',
    '1 участник': '1 member',
    'Участник': 'Member',
    'Участники': 'Members',
    'Участников пока нет': 'No members yet',
    'Учет расходов в путешествиях': 'Trip expense tracking',
    'Это действие нельзя отменить.': 'This action cannot be undone.',
    'Язык': 'Language',
    'Яркий интерфейс': 'Bright interface',
    'уже участник': 'already member',
  };

  static final List<_PatternTranslation> _patterns = [
    _PatternTranslation(
      pattern: RegExp(r'^(\\d+) участников$'),
      resolve: (match) => '${match.group(1)} members',
    ),
    _PatternTranslation(
      pattern: RegExp(r'^Категория #(\\d+)$'),
      resolve: (match) => 'Category #${match.group(1)}',
    ),
    _PatternTranslation(
      pattern: RegExp(r'^Категория (\\d+)$'),
      resolve: (match) => 'Category ${match.group(1)}',
    ),
  ];
}

class _PatternTranslation {
  const _PatternTranslation({required this.pattern, required this.resolve});

  final RegExp pattern;
  final String Function(RegExpMatch match) resolve;
}
