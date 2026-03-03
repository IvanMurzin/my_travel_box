import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/utils/app_dates.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/trips/entity/create_trip_input.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_state.dart';
import 'package:my_travel_box/presentation/meta/widget/currency_picker_sheet.dart';

class CreateTripSheet extends StatefulWidget {
  const CreateTripSheet({super.key});

  static Future<CreateTripInput?> show(BuildContext context) {
    return showModalBottomSheet<CreateTripInput>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return const CreateTripSheet();
      },
    );
  }

  @override
  State<CreateTripSheet> createState() => _CreateTripSheetState();
}

class _CreateTripSheetState extends State<CreateTripSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  CurrencyEntity? _selectedCurrency;
  DateTime? _startsAt;
  DateTime? _endsAt;
  String? _nameError;
  String? _currencyError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocBuilder<MetaCubit, MetaState>(
      builder: (context, metaState) {
        return DSBottomSheet(
          title: 'Создать путешествие',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DSTextField(
                controller: _nameController,
                hintText: 'Название',
                errorText: _nameError,
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() {
                      _nameError = null;
                    });
                  }
                },
              ),
              SizedBox(height: tokens.spacing.s),
              DSSelectField(
                label: 'Базовая валюта',
                hintText: 'Выберите валюту',
                value: _selectedCurrency == null
                    ? null
                    : '${_selectedCurrency!.code} · ${_selectedCurrency!.name}',
                onTap: metaState.currencies.isEmpty
                    ? null
                    : () async {
                        final selected = await CurrencyPickerSheet.show(
                          context,
                          currencies: metaState.currencies,
                          selectedCurrencyCode: _selectedCurrency?.code,
                        );

                        if (!mounted || selected == null) {
                          return;
                        }

                        setState(() {
                          _selectedCurrency = selected;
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
                label: 'Даты',
                hintText: 'Не выбраны',
                value: _datesLabel,
                onTap: () async {
                  final now = DateTime.now();
                  final pickedRange = await showDateRangePicker(
                    context: context,
                    firstDate: AppDates.pickerFirstDate(now),
                    lastDate: AppDates.pickerLastDate(now),
                    initialDateRange: _startsAt == null || _endsAt == null
                        ? null
                        : DateTimeRange(start: _startsAt!, end: _endsAt!),
                  );

                  if (!mounted || pickedRange == null) {
                    return;
                  }

                  setState(() {
                    _startsAt = pickedRange.start;
                    _endsAt = pickedRange.end;
                  });
                },
              ),
              SizedBox(height: tokens.spacing.s),
              DSTextField(
                controller: _descriptionController,
                hintText: 'Описание (опционально)',
              ),
              SizedBox(height: tokens.spacing.l),
              DSButton(label: 'Создать', onPressed: _onCreatePressed),
            ],
          ),
        );
      },
    );
  }

  String? get _datesLabel {
    if (_startsAt == null || _endsAt == null) {
      return null;
    }

    final formatter = DateFormat('dd MMM yyyy');
    return '${formatter.format(_startsAt!)} - ${formatter.format(_endsAt!)}';
  }

  void _onCreatePressed() {
    final name = _nameController.text.trim();

    if (name.isEmpty || name.length > 64 || _selectedCurrency == null) {
      setState(() {
        _nameError = name.isEmpty || name.length > 64
            ? 'Введите название 1-64 символа'
            : null;
        _currencyError = _selectedCurrency == null
            ? 'Выберите базовую валюту'
            : null;
      });
      return;
    }

    Navigator.of(context).pop(
      CreateTripInput(
        name: name,
        baseCurrencyCode: _selectedCurrency!.code,
        startsAt: _startsAt,
        endsAt: _endsAt,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        timezone: 'UTC',
      ),
    );
  }
}
