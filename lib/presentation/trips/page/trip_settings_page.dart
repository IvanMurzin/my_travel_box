import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/trips/entity/update_trip_input.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_state.dart';
import 'package:my_travel_box/presentation/meta/widget/currency_picker_sheet.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_cubit.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_state.dart';

class TripSettingsPage extends StatelessWidget {
  const TripSettingsPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripCubit>()..load(tripId),
      child: _TripSettingsView(tripId: tripId),
    );
  }
}

class _TripSettingsView extends StatefulWidget {
  const _TripSettingsView({required this.tripId});

  final String tripId;

  @override
  State<_TripSettingsView> createState() => _TripSettingsViewState();
}

class _TripSettingsViewState extends State<_TripSettingsView> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  DateTime? _startsAt;
  DateTime? _endsAt;
  String? _selectedCurrencyCode;
  String? _nameError;
  String? _currencyError;
  bool _initialized = false;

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

    return BlocConsumer<TripCubit, TripState>(
      listenWhen: (previous, current) {
        return previous.trip != current.trip ||
            previous.actionErrorMessage != current.actionErrorMessage ||
            previous.actionSuccessMessage != current.actionSuccessMessage;
      },
      listener: (context, state) {
        final trip = state.trip;
        if (!_initialized && trip != null) {
          setState(() {
            _nameController.text = trip.name;
            _descriptionController.text = trip.description ?? '';
            _selectedCurrencyCode = trip.baseCurrencyCode;
            _startsAt = trip.startsAt;
            _endsAt = trip.endsAt;
            _initialized = true;
          });
        }

        if (state.actionErrorMessage != null) {
          DSSnackbar.show(
            context,
            message: state.actionErrorMessage!,
            tone: DSSnackbarTone.error,
          );
          context.read<TripCubit>().clearActionFeedback();
        }

        if (state.actionSuccessMessage != null) {
          DSSnackbar.show(context, message: state.actionSuccessMessage!);
          context.read<TripCubit>().clearActionFeedback();
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final trip = state.trip;

        return DSScaffold(
          appBar: const DSAppBar(title: 'Настройки путешествия'),
          body: switch (state.status) {
            TripStatus.loading => const Center(child: DSLoading()),
            TripStatus.error => Center(
              child: SizedBox(
                width: 360,
                child: DSEmptyState(
                  icon: Icons.sync_problem_outlined,
                  title: 'Не удалось загрузить настройки',
                  description: state.errorMessage ?? 'Попробуйте снова',
                  primaryButtonLabel: 'Повторить',
                  onPrimaryPressed: () {
                    context.read<TripCubit>().load(widget.tripId);
                  },
                ),
              ),
            ),
            TripStatus.success =>
              trip == null
                  ? const SizedBox.shrink()
                  : BlocBuilder<MetaCubit, MetaState>(
                      builder: (context, metaState) {
                        CurrencyEntity? selectedCurrency;
                        for (final item in metaState.currencies) {
                          if (item.code == _selectedCurrencyCode) {
                            selectedCurrency = item;
                            break;
                          }
                        }

                        return SingleChildScrollView(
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
                                value: selectedCurrency == null
                                    ? _selectedCurrencyCode
                                    : '${selectedCurrency.code} · ${selectedCurrency.name}',
                                onTap: metaState.currencies.isEmpty
                                    ? null
                                    : () async {
                                        final picked =
                                            await CurrencyPickerSheet.show(
                                              context,
                                              currencies: metaState.currencies,
                                              selectedCurrencyCode:
                                                  _selectedCurrencyCode,
                                            );

                                        if (!mounted || picked == null) {
                                          return;
                                        }

                                        setState(() {
                                          _selectedCurrencyCode = picked.code;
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
                                  final pickedRange = await showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime.now().subtract(
                                      const Duration(days: 3650),
                                    ),
                                    lastDate: DateTime.now().add(
                                      const Duration(days: 3650),
                                    ),
                                    initialDateRange:
                                        _startsAt == null || _endsAt == null
                                        ? null
                                        : DateTimeRange(
                                            start: _startsAt!,
                                            end: _endsAt!,
                                          ),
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
                              DSButton(
                                label: 'Сохранить',
                                isLoading: state.isSubmitting,
                                onPressed: state.isSubmitting
                                    ? null
                                    : () {
                                        _onSavePressed(context, trip.timezone);
                                      },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          },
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

  void _onSavePressed(BuildContext context, String timezone) {
    final name = _nameController.text.trim();

    if (name.isEmpty || name.length > 64 || _selectedCurrencyCode == null) {
      setState(() {
        _nameError = name.isEmpty || name.length > 64
            ? 'Введите название 1-64 символа'
            : null;
        _currencyError = _selectedCurrencyCode == null
            ? 'Выберите базовую валюту'
            : null;
      });
      return;
    }

    context.read<TripCubit>().updateTrip(
      UpdateTripInput(
        tripId: widget.tripId,
        name: name,
        baseCurrencyCode: _selectedCurrencyCode,
        startsAt: _startsAt,
        endsAt: _endsAt,
        description: _descriptionController.text.trim(),
        timezone: timezone,
      ),
    );
  }
}
