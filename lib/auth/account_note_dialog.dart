import 'package:flutter/material.dart';

class AccountNoteDialog extends StatefulWidget {
  const AccountNoteDialog({super.key, required this.initialNote});

  final String initialNote;

  @override
  State<AccountNoteDialog> createState() => _AccountNoteDialogState();
}

class _AccountNoteDialogState extends State<AccountNoteDialog> {
  late String _note = widget.initialNote;

  void _save() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pop(_note.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('账号备注'),
      content: TextFormField(
        initialValue: widget.initialNote,
        autofocus: true,
        maxLength: 40,
        decoration: const InputDecoration(
          labelText: '备注（选填）',
          border: OutlineInputBorder(),
        ),
        textInputAction: TextInputAction.done,
        onChanged: (value) => _note = value,
        onFieldSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ],
    );
  }
}
