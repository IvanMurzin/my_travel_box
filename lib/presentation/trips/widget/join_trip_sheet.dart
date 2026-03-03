import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class JoinTripSheet extends StatefulWidget {
  const JoinTripSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return const JoinTripSheet();
      },
    );
  }

  @override
  State<JoinTripSheet> createState() => _JoinTripSheetState();
}

class _JoinTripSheetState extends State<JoinTripSheet> {
  late final TextEditingController _codeController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: 'Присоединиться по коду',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DSTextField(
            controller: _codeController,
            hintText: 'Введите код',
            errorText: _error,
            onChanged: (_) {
              if (_error != null) {
                setState(() {
                  _error = null;
                });
              }
            },
          ),
          SizedBox(height: tokens.spacing.l),
          DSButton(label: 'Присоединиться', onPressed: _onJoinPressed),
        ],
      ),
    );
  }

  void _onJoinPressed() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length < 6 || code.length > 12) {
      setState(() {
        _error = 'Код должен быть 6-12 символов';
      });
      return;
    }

    Navigator.of(context).pop(code);
  }
}
