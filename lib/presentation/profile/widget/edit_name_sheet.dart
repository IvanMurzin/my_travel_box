import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class EditNameSheet extends StatefulWidget {
  const EditNameSheet({super.key, required this.initialName});

  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    required String initialName,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return EditNameSheet(initialName: initialName);
      },
    );
  }

  @override
  State<EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<EditNameSheet> {
  late final TextEditingController _nameController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _nameController.text.trim();

    if (value.isEmpty) {
      setState(() {
        _errorText = 'Введите имя';
      });
      return;
    }

    if (value.length > 64) {
      setState(() {
        _errorText = 'Максимум 64 символа';
      });
      return;
    }

    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: 'Изменить имя',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DSTextField(
            controller: _nameController,
            hintText: 'Имя',
            errorText: _errorText,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() {
                  _errorText = null;
                });
              }
            },
            onSubmitted: (_) => _submit(),
          ),
          SizedBox(height: tokens.spacing.l),
          DSButton(label: 'Сохранить', onPressed: _submit),
        ],
      ),
    );
  }
}
