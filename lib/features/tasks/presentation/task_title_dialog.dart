import 'package:flutter/material.dart';

/// Asks for a task title. Returns the trimmed title, or null if cancelled.
/// Pass [initial] to edit an existing title.
Future<String?> showTaskTitleDialog(BuildContext context, {String? initial}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TaskTitleDialog(initial: initial),
  );
}

class _TaskTitleDialog extends StatefulWidget {
  const _TaskTitleDialog({this.initial});

  final String? initial;

  @override
  State<_TaskTitleDialog> createState() => _TaskTitleDialogState();
}

class _TaskTitleDialogState extends State<_TaskTitleDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  String get _title => _controller.text.trim();

  void _save() {
    if (_title.isNotEmpty) Navigator.of(context).pop(_title);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return AlertDialog(
      title: Text(editing ? 'Edit task' : 'New task'),
      content: TextField(
        key: const Key('taskTitleField'),
        controller: _controller,
        autofocus: true,
        maxLength: 500, // same limit as the database column
        decoration: const InputDecoration(hintText: 'What needs doing?'),
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}), // refresh the Save button
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _title.isEmpty ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
