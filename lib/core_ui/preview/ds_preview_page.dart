import 'package:flutter/material.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/l10n/app_localizations.dart';

import '../components/ds_app_bar.dart';
import '../components/ds_bottom_nav.dart';
import '../components/ds_bottom_sheet.dart';
import '../components/ds_button.dart';
import '../components/ds_card.dart';
import '../components/ds_chip.dart';
import '../components/ds_dialog.dart';
import '../components/ds_empty_state.dart';
import '../components/ds_icon_button.dart';
import '../components/ds_list_item.dart';
import '../components/ds_loading.dart';
import '../components/ds_scaffold.dart';
import '../components/ds_select_field.dart';
import '../components/ds_snackbar.dart';
import '../components/ds_tab_bar.dart';
import '../components/ds_text_field.dart';
import '../theme/ds_theme_controller.dart';
import '../tokens/ds_tokens.dart';

class DSPreviewPage extends StatefulWidget {
  const DSPreviewPage({super.key});

  @override
  State<DSPreviewPage> createState() => _DSPreviewPageState();
}

class _DSPreviewPageState extends State<DSPreviewPage> {
  int _tabIndex = 0;
  int _chipIndex = 0;
  int _navIndex = 0;
  int _textPresetIndex = 0;

  final TextEditingController _defaultController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _dynamicTextController = TextEditingController();

  @override
  void dispose() {
    _defaultController.dispose();
    _searchController.dispose();
    _dynamicTextController.dispose();
    super.dispose();
  }

  void _applyTextPreset(AppLocalizations l10n, int index) {
    final text = index == 0 ? l10n.dsButtonPrimary : l10n.dsLongDemoText;
    _dynamicTextController
      ..text = text
      ..selection = TextSelection.collapsed(offset: text.length);
    setState(() {
      _textPresetIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final l10n = AppLocalizations.of(context)!;
    final themeController = getIt<DSThemeController>();

    if (_dynamicTextController.text.isEmpty) {
      _dynamicTextController.text = l10n.dsButtonPrimary;
    }

    final demoText = _dynamicTextController.text.trim().isEmpty
        ? l10n.dsButtonPrimary
        : _dynamicTextController.text.trim();

    return DSScaffold(
      heroBackground: true,
      appBar: DSAppBar(
        title: l10n.dsPreviewTitle,
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeController,
            builder: (context, state, _) {
              return DSIconButton(
                icon: state == ThemeMode.dark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                variant: DSIconButtonVariant.ghost,
                onPressed: () {
                  if (state == ThemeMode.dark) {
                    themeController.setMode(AppThemeMode.light);
                    return;
                  }
                  themeController.setMode(AppThemeMode.dark);
                },
              );
            },
          ),
          DSIconButton(
            icon: Icons.notifications_none,
            variant: DSIconButtonVariant.ghost,
            onPressed: () => DSSnackbar.show(
              context,
              message: l10n.dsPreviewNotifications,
              tone: DSSnackbarTone.info,
            ),
          ),
        ],
      ),
      bottomNavigationBar: DSBottomNav(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
        items: [
          DSBottomNavItem(
            icon: Icons.home_outlined,
            label: l10n.dsBottomNavHome,
          ),
          DSBottomNavItem(
            icon: Icons.receipt_long_outlined,
            label: l10n.dsBottomNavSpends,
          ),
          DSBottomNavItem(
            icon: Icons.person_outline,
            label: l10n.dsBottomNavProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dsSectionTypography, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.dsDisplayExample, style: tokens.typography.display),
                  SizedBox(height: tokens.spacing.s),
                  Text(l10n.dsHeadingOne, style: tokens.typography.h1),
                  SizedBox(height: tokens.spacing.s),
                  Text(l10n.dsHeadingTwo, style: tokens.typography.h2),
                  SizedBox(height: tokens.spacing.s),
                  Text(l10n.dsBodyText, style: tokens.typography.body),
                  SizedBox(height: tokens.spacing.s),
                  Text(
                    l10n.dsBodyMutedText,
                    style: tokens.typography.bodyMuted,
                  ),
                  SizedBox(height: tokens.spacing.s),
                  Text(l10n.dsCaptionText, style: tokens.typography.caption),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionTextControl, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSTextField(
              controller: _dynamicTextController,
              hintText: l10n.dsTextControlHint,
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: tokens.spacing.s),
            Row(
              children: [
                DSChip(
                  label: l10n.dsTextPresetShort,
                  selected: _textPresetIndex == 0,
                  onTap: () => _applyTextPreset(l10n, 0),
                ),
                SizedBox(width: tokens.spacing.s),
                DSChip(
                  label: l10n.dsTextPresetLong,
                  selected: _textPresetIndex == 1,
                  onTap: () => _applyTextPreset(l10n, 1),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionButtons, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSButton(label: demoText, onPressed: null),
            SizedBox(height: tokens.spacing.s),
            DSButton(label: demoText, onPressed: () {}),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonSecondary,
              variant: DSButtonVariant.secondary,
              onPressed: () {},
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonGhost,
              variant: DSButtonVariant.ghost,
              onPressed: () {},
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonDestructive,
              variant: DSButtonVariant.destructive,
              onPressed: () {},
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonLoading,
              onPressed: () {},
              isLoading: true,
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionIconButtons, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            Row(
              children: [
                DSIconButton(
                  icon: Icons.edit_outlined,
                  variant: DSIconButtonVariant.standard,
                  onPressed: () {},
                ),
                SizedBox(width: tokens.spacing.s),
                DSIconButton(
                  icon: Icons.star_outline,
                  variant: DSIconButtonVariant.ghost,
                  onPressed: () {},
                ),
                SizedBox(width: tokens.spacing.s),
                DSIconButton(
                  icon: Icons.delete_outline,
                  variant: DSIconButtonVariant.destructive,
                  onPressed: () {},
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionFields, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSTextField(
              controller: _defaultController,
              hintText: l10n.dsFieldDefault,
            ),
            SizedBox(height: tokens.spacing.s),
            DSTextField(
              controller: _searchController,
              hintText: l10n.dsFieldSearch,
              variant: DSTextFieldVariant.search,
            ),
            SizedBox(height: tokens.spacing.s),
            DSTextField(
              hintText: l10n.dsFieldError,
              errorText: l10n.dsFieldErrorRequired,
            ),
            SizedBox(height: tokens.spacing.s),
            DSSelectField(
              label: l10n.dsSelectCategoryLabel,
              hintText: l10n.dsSelectCategoryHint,
              value: l10n.dsSelectCategoryValue,
              onTap: () {
                showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (sheetContext) {
                    return DSBottomSheet(
                      title: l10n.dsSheetCategoriesTitle,
                      search: DSTextField(
                        hintText: l10n.dsSheetSearchCategory,
                        variant: DSTextFieldVariant.search,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DSListItem(
                            title: l10n.dsCategoryFlights,
                            subtitle: l10n.dsCategoryFlightsSubtitle,
                            trailing: const Icon(Icons.chevron_right),
                          ),
                          DSListItem(
                            title: l10n.dsCategoryAccommodation,
                            subtitle: l10n.dsCategoryAccommodationSubtitle,
                            trailing: const Icon(Icons.chevron_right),
                          ),
                          DSListItem(
                            title: l10n.dsCategoryFood,
                            subtitle: l10n.dsCategoryFoodSubtitle,
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionCards, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSCard(
              child: Column(
                children: [
                  DSListItem(
                    title: demoText,
                    subtitle: l10n.dsTripDateRange,
                    leading: Icon(
                      Icons.flight_takeoff,
                      color: tokens.colors.accentA,
                    ),
                    trailing: Text(
                      l10n.dsTripAmount,
                      style: tokens.typography.h2,
                    ),
                  ),
                  Divider(color: tokens.colors.divider, height: 1),
                  DSListItem(
                    title: l10n.dsTransferTitle,
                    subtitle: l10n.dsTransferDate,
                    leading: Icon(
                      Icons.directions_car_outlined,
                      color: tokens.colors.textSecondary,
                    ),
                    trailing: Text(
                      l10n.dsTransferAmount,
                      style: tokens.typography.body,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.s),
            DSCard(
              variant: DSCardVariant.highlight,
              child: DSListItem(
                title: l10n.dsPremiumPlan,
                subtitle: l10n.dsPremiumPlanSubtitle,
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionChipsTabs, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            Row(
              children: [
                DSChip(
                  label: l10n.dsChipAll,
                  selected: _chipIndex == 0,
                  onTap: () => setState(() => _chipIndex = 0),
                ),
                SizedBox(width: tokens.spacing.s),
                DSChip(
                  label: l10n.dsChipUpcoming,
                  selected: _chipIndex == 1,
                  onTap: () => setState(() => _chipIndex = 1),
                ),
                SizedBox(width: tokens.spacing.s),
                DSChip(
                  label: l10n.dsChipPast,
                  selected: _chipIndex == 2,
                  onTap: () => setState(() => _chipIndex = 2),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.l),
            DSTabBar(
              tabs: [l10n.dsTabTripView, l10n.dsTabSpendView],
              currentIndex: _tabIndex,
              onTap: (index) => setState(() => _tabIndex = index),
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionOverlays, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSButton(
              label: l10n.dsButtonOpenSheet,
              variant: DSButtonVariant.secondary,
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (sheetContext) {
                    return DSBottomSheet(
                      title: l10n.dsSheetFiltersTitle,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DSChip(
                            label: l10n.dsFilterUpcoming,
                            selected: true,
                            onTap: () {},
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSChip(
                            label: l10n.dsFilterShared,
                            selected: false,
                            onTap: () {},
                          ),
                          SizedBox(height: tokens.spacing.xl),
                          DSButton(
                            label: l10n.dsButtonApply,
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonShowSnackbar,
              variant: DSButtonVariant.secondary,
              onPressed: () => DSSnackbar.show(
                context,
                message: l10n.dsSnackbarSuccess,
                tone: DSSnackbarTone.success,
              ),
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: l10n.dsButtonShowDialog,
              variant: DSButtonVariant.secondary,
              onPressed: () {
                DSDialog.show<void>(
                  context,
                  title: l10n.dsDialogDeleteTitle,
                  description: l10n.dsDialogDeleteDescription,
                  confirmText: l10n.dsDialogDelete,
                  cancelText: l10n.dsDialogCancel,
                  destructive: true,
                );
              },
            ),
            SizedBox(height: tokens.spacing.xl),
            Text(l10n.dsSectionEmptyLoading, style: tokens.typography.h1),
            SizedBox(height: tokens.spacing.m),
            DSEmptyState(
              icon: Icons.luggage_outlined,
              title: demoText,
              description: l10n.dsEmptyDescription,
              primaryButtonLabel: l10n.dsEmptyPrimaryButton,
              onPrimaryPressed: () {},
              secondaryButtonLabel: l10n.dsEmptySecondaryButton,
              onSecondaryPressed: () {},
            ),
            SizedBox(height: tokens.spacing.l),
            const Row(
              children: [
                DSLoading(size: 20),
                SizedBox(width: 12),
                DSLoading(type: DSLoadingType.skeleton, width: 120, height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
