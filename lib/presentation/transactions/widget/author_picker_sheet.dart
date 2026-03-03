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
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return AuthorPickerSheet(
          members: members,
          selectedAuthorUserId: selectedAuthorUserId,
          isShared: isShared,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: 'Автор',
      child: SizedBox(
        height: 360,
        child: ListView(
          children: [
            _AuthorPickerListItem(
              title: 'Совместно',
              subtitle: 'Общая трата',
              isSelected: isShared,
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
}

class _AuthorPickerListItem extends StatelessWidget {
  const _AuthorPickerListItem({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      child: DSListItem(
        title: title,
        subtitle: subtitle,
        trailing: isSelected
            ? Icon(Icons.check, color: tokens.colors.accentA)
            : null,
        onTap: onTap,
      ),
    );
  }
}
