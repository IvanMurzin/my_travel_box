import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/core/utils/app_dates.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/update_tx_input.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/presentation/meta/widget/category_picker_sheet.dart';
import 'package:my_travel_box/presentation/meta/widget/currency_picker_sheet.dart';
import 'package:my_travel_box/presentation/transactions/widget/author_picker_sheet.dart';

class EditTxPage extends StatefulWidget {
  const EditTxPage({
    super.key,
    required this.tripId,
    required this.transaction,
    required this.currencies,
    required this.categories,
    required this.members,
  });

  final String tripId;
  final TransactionEntity transaction;
  final List<CurrencyEntity> currencies;
  final List<CategoryEntity> categories;
  final List<TripMemberEntity> members;

  static Future<UpdateTxInput?> show(
    BuildContext context, {
    required String tripId,
    required TransactionEntity transaction,
    required List<CurrencyEntity> currencies,
    required List<CategoryEntity> categories,
    required List<TripMemberEntity> members,
  }) {
    return Navigator.of(context).push<UpdateTxInput>(
      MaterialPageRoute(
        builder: (_) => EditTxPage(
          tripId: tripId,
          transaction: transaction,
          currencies: currencies,
          categories: categories,
          members: members,
        ),
      ),
    );
  }

  @override
  State<EditTxPage> createState() => _EditTxPageState();
}

class _EditTxPageState extends State<EditTxPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  late DateTime _occurredAt;
  late String _currencyCode;
  late int _categoryId;
  late String? _authorUserId;
  late bool _isShared;

  String? _titleError;
  String? _amountError;
  String? _currencyError;
  String? _categoryError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.transaction.title);
    _amountController = TextEditingController(
      text: widget.transaction.amount.value,
    );
    _descriptionController = TextEditingController(
      text: widget.transaction.description ?? '',
    );
    _occurredAt = widget.transaction.occurredAt.toLocal();
    _currencyCode = widget.transaction.currencyCode;
    _categoryId = widget.transaction.categoryId;
    _authorUserId = widget.transaction.authorUserId;
    _isShared = widget.transaction.isShared;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSScaffold(
      appBar: const DSAppBar(title: 'Редактировать'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DSTextField(
              controller: _titleController,
              hintText: 'Название',
              errorText: _titleError,
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() {
                    _titleError = null;
                  });
                }
              },
            ),
            SizedBox(height: tokens.spacing.s),
            DSTextField(
              controller: _amountController,
              hintText: 'Сумма',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: _amountError,
              onChanged: (_) {
                if (_amountError != null) {
                  setState(() {
                    _amountError = null;
                  });
                }
              },
            ),
            SizedBox(height: tokens.spacing.s),
            DSSelectField(
              label: 'Валюта',
              hintText: 'Выберите валюту',
              value: _currencyLabel,
              onTap: widget.currencies.isEmpty
                  ? null
                  : () async {
                      final selected = await CurrencyPickerSheet.show(
                        context,
                        currencies: widget.currencies,
                        selectedCurrencyCode: _currencyCode,
                      );

                      if (!mounted || selected == null) {
                        return;
                      }

                      setState(() {
                        _currencyCode = selected.code;
                        _currencyError = null;
                      });
                    },
            ),
            if (_currencyError != null) ...[
              SizedBox(height: tokens.spacing.xs),
              Text(
                _currencyError!,
                style: tokens.typography.caption.copyWith(
                  color: tokens.colors.error,
                ),
              ),
            ],
            SizedBox(height: tokens.spacing.s),
            DSSelectField(
              label: 'Категория',
              hintText: 'Выберите категорию',
              value: _categoryLabel,
              onTap: widget.categories.isEmpty
                  ? null
                  : () async {
                      final selected = await CategoryPickerSheet.show(
                        context,
                        categories: widget.categories,
                        selectedCategoryId: _categoryId,
                      );

                      if (!mounted || selected == null) {
                        return;
                      }

                      setState(() {
                        _categoryId = selected.id;
                        _categoryError = null;
                      });
                    },
            ),
            if (_categoryError != null) ...[
              SizedBox(height: tokens.spacing.xs),
              Text(
                _categoryError!,
                style: tokens.typography.caption.copyWith(
                  color: tokens.colors.error,
                ),
              ),
            ],
            SizedBox(height: tokens.spacing.s),
            DSSelectField(
              label: 'Дата и время',
              hintText: 'Выберите дату и время',
              value: _dateTimeLabel,
              onTap: _pickDateTime,
            ),
            SizedBox(height: tokens.spacing.s),
            DSSelectField(
              label: 'Автор',
              hintText: 'Выберите автора',
              value: _authorLabel,
              onTap: () async {
                final selected = await AuthorPickerSheet.show(
                  context,
                  members: widget.members,
                  selectedAuthorUserId: _authorUserId,
                  isShared: _isShared,
                );

                if (!mounted || selected == null) {
                  return;
                }

                setState(() {
                  _isShared = selected.isShared;
                  _authorUserId = selected.authorUserId;
                });
              },
            ),
            SizedBox(height: tokens.spacing.s),
            DSTextField(
              controller: _descriptionController,
              hintText: 'Описание (опционально)',
            ),
            SizedBox(height: tokens.spacing.xl),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.spacing.l,
            tokens.spacing.s,
            tokens.spacing.l,
            tokens.spacing.l,
          ),
          child: DSButton(label: 'Сохранить', onPressed: _onSavePressed),
        ),
      ),
    );
  }

  String? get _currencyLabel {
    for (final currency in widget.currencies) {
      if (currency.code == _currencyCode) {
        return '${currency.code} · ${currency.name}';
      }
    }

    return _currencyCode;
  }

  String? get _categoryLabel {
    for (final category in widget.categories) {
      if (category.id == _categoryId) {
        return category.title;
      }
    }

    return null;
  }

  String get _dateTimeLabel {
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd.MM.yyyy HH:mm', locale);
    return formatter.format(_occurredAt.toLocal());
  }

  String get _authorLabel {
    if (_isShared) {
      return 'Совместно';
    }

    final userId = _authorUserId;
    if (userId == null) {
      return 'Личное';
    }

    for (final member in widget.members) {
      if (member.userId == userId) {
        return member.name;
      }
    }

    return 'Личное';
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      firstDate: AppDates.pickerFirstDate(now),
      lastDate: AppDates.pickerLastDate(now),
      initialDate: _occurredAt,
    );

    if (!mounted || pickedDate == null) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          _occurredAt.hour,
          _occurredAt.minute,
        ),
      ),
    );

    if (!mounted || pickedTime == null) {
      return;
    }

    setState(() {
      _occurredAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _onSavePressed() {
    final title = _titleController.text.trim();
    final amountRaw = _amountController.text.trim().replaceAll(',', '.');
    final parsedAmount = _tryParsePositiveAmount(amountRaw);

    final hasTitleError = title.isEmpty || title.length > 64;
    final hasAmountError = parsedAmount == null;
    final hasCurrencyError = _currencyCode.isEmpty;
    final hasCategoryError = _categoryId <= 0;

    if (hasTitleError ||
        hasAmountError ||
        hasCurrencyError ||
        hasCategoryError) {
      setState(() {
        _titleError = hasTitleError ? 'Введите название 1-64 символа' : null;
        _amountError = hasAmountError ? 'Введите сумму больше 0' : null;
        _currencyError = hasCurrencyError ? 'Выберите валюту' : null;
        _categoryError = hasCategoryError ? 'Выберите категорию' : null;
      });
      return;
    }

    final description = _descriptionController.text.trim();

    Navigator.of(context).pop(
      UpdateTxInput(
        tripId: widget.tripId,
        txId: widget.transaction.id,
        title: title,
        amount: parsedAmount,
        currencyCode: _currencyCode,
        occurredAt: _occurredAt.toUtc(),
        categoryId: _categoryId,
        description: description.isEmpty ? null : description,
        authorUserId: _isShared ? null : _authorUserId,
        isShared: _isShared,
      ),
    );
  }

  Decimal? _tryParsePositiveAmount(String value) {
    try {
      final decimal = Decimal.parse(value);
      if (decimal.value == '0' || decimal.value.startsWith('-')) {
        return null;
      }
      return decimal;
    } catch (_) {
      return null;
    }
  }
}
