import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';

class TxAuthorSelection {
  const TxAuthorSelection({
    required this.isShared,
    required this.authorUserId,
    required this.title,
  });

  final bool isShared;
  final String? authorUserId;
  final String title;
}

class AuthorPickerSheet extends StatelessWidget {
  const AuthorPickerSheet({
    super.key,
    required this.members,
    required this.selectedAuthorUserId,
    required this.isShared,
  });

  final List<TripMemberEntity> members;
  final String? selectedAuthorUserId;
  final bool isShared;

  static Future<TxAuthorSelection?> show(
    BuildContext context, {
    required List<TripMemberEntity> members,
    required String? selectedAuthorUserId,
    required bool isShared,
  }) {
    return showModalBottomSheet<TxAuthorSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.94,
          child: AuthorPickerSheet(
            members: members,
            selectedAuthorUserId: selectedAuthorUserId,
            isShared: isShared,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: 'Автор',
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.m,
        tokens.spacing.s,
        tokens.spacing.m,
        tokens.spacing.m,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: ListView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + tokens.spacing.x2l,
          ),
          children: [
            _AuthorPickerListItem(
              title: 'Совместно',
              subtitle: 'Общая трата',
              isSelected: isShared,
              leading: CircleAvatar(
                radius: tokens.spacing.xl,
                backgroundColor: tokens.colors.accentA.withAlpha(40),
                child: Icon(
                  Icons.groups_2_rounded,
                  size: tokens.spacing.xl,
                  color: tokens.colors.accentA,
                ),
              ),
              tintColor: tokens.colors.accentA,
              onTap: () {
                Navigator.of(context).pop(
                  const TxAuthorSelection(
                    isShared: true,
                    authorUserId: null,
                    title: 'Совместно',
                  ),
                );
              },
            ),
            SizedBox(height: tokens.spacing.s),
            for (var index = 0; index < members.length; index++) ...[
              _AuthorPickerListItem(
                title: members[index].name,
                subtitle: members[index].isCreator ? 'Создатель' : 'Участник',
                isSelected:
                    !isShared && selectedAuthorUserId == members[index].userId,
                leading: CircleAvatar(
                  radius: tokens.spacing.xl,
                  backgroundColor: tokens.colors.accentMuted.withAlpha(96),
                  child: Text(
                    _avatar(members[index].name),
                    style: tokens.typography.body.copyWith(
                      color: tokens.colors.textPrimary,
                    ),
                  ),
                ),
                tintColor: tokens.colors.textTertiary,
                onTap: () {
                  Navigator.of(context).pop(
                    TxAuthorSelection(
                      isShared: false,
                      authorUserId: members[index].userId,
                      title: members[index].name,
                    ),
                  );
                },
              ),
              if (index < members.length - 1)
                SizedBox(height: tokens.spacing.s),
            ],
          ],
        ),
      ),
    );
  }

  String _avatar(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      return '?';
    }
    return normalized.characters.first.toUpperCase();
  }
}

class _AuthorPickerListItem extends StatelessWidget {
  const _AuthorPickerListItem({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.isSelected,
    required this.tintColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget leading;
  final bool isSelected;
  final Color tintColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      contentPadding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(color: tintColor.withAlpha(14)),
        child: DSListItem(
          variant: DSListItemVariant.compact,
          leading: leading,
          title: title,
          subtitle: subtitle,
          trailing: isSelected
              ? Icon(Icons.check, color: tokens.colors.accentA)
              : null,
          onTap: onTap,
        ),
      ),
    );
  }
}
