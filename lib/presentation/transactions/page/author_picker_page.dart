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

class AuthorPickerPage extends StatefulWidget {
  const AuthorPickerPage({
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
    return Navigator.of(context).push<TxAuthorSelection>(
      MaterialPageRoute(
        builder: (_) => AuthorPickerPage(
          members: members,
          selectedAuthorUserId: selectedAuthorUserId,
          isShared: isShared,
        ),
      ),
    );
  }

  @override
  State<AuthorPickerPage> createState() => _AuthorPickerPageState();
}

class _AuthorPickerPageState extends State<AuthorPickerPage> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final members = _buildFilteredMembers(widget.members, _query);

    return DSPickerPage(
      title: 'Автор',
      searchController: _searchController,
      searchHintText: 'Поиск участника',
      onSearchChanged: (value) {
        setState(() {
          _query = value;
        });
      },
      child: ListView(
        children: [
          DSCard(
            child: DSListItem(
              variant: DSListItemVariant.compact,
              leading: CircleAvatar(
                radius: tokens.spacing.l,
                backgroundColor: tokens.colors.accentMuted,
                child: Icon(
                  Icons.groups_outlined,
                  size: tokens.spacing.l,
                  color: tokens.colors.accentA,
                ),
              ),
              title: 'Совместно',
              subtitle: 'Общая трата',
              trailing: widget.isShared
                  ? Icon(Icons.check, color: tokens.colors.accentA)
                  : null,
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
          ),
          SizedBox(height: tokens.spacing.s),
          for (var index = 0; index < members.length; index++) ...[
            DSCard(
              child: DSListItem(
                variant: DSListItemVariant.compact,
                leading: CircleAvatar(
                  radius: tokens.spacing.l,
                  backgroundColor: tokens.colors.surfaceAlt,
                  child: Text(
                    _avatar(members[index].name),
                    style: tokens.typography.caption.copyWith(
                      color: tokens.colors.textPrimary,
                    ),
                  ),
                ),
                title: members[index].name,
                subtitle: members[index].isCreator ? 'Создатель' : 'Участник',
                trailing:
                    !widget.isShared &&
                        widget.selectedAuthorUserId == members[index].userId
                    ? Icon(Icons.check, color: tokens.colors.accentA)
                    : null,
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
            ),
            if (index < members.length - 1) SizedBox(height: tokens.spacing.s),
          ],
        ],
      ),
    );
  }

  List<TripMemberEntity> _buildFilteredMembers(
    List<TripMemberEntity> members,
    String query,
  ) {
    final normalized = query.trim().toLowerCase();
    final filtered = members
        .where((member) {
          if (normalized.isEmpty) {
            return true;
          }
          return member.name.toLowerCase().contains(normalized);
        })
        .toList(growable: false);

    final sorted = [...filtered];
    sorted.sort((left, right) {
      if (left.isCreator && !right.isCreator) {
        return -1;
      }
      if (!left.isCreator && right.isCreator) {
        return 1;
      }
      return left.name.toLowerCase().compareTo(right.name.toLowerCase());
    });
    return sorted;
  }

  String _avatar(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      return '?';
    }
    return normalized.characters.first.toUpperCase();
  }
}
