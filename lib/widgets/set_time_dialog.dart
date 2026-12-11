import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SetTimeDialog extends StatefulWidget {
  const SetTimeDialog({super.key});

  @override
  State<SetTimeDialog> createState() => _SetTimeDialogState();
}

class _SetTimeDialogState extends State<SetTimeDialog> {
  // The starting value. The picker and the variable below both use it,
  // so tapping OK without scrolling still returns something sensible.
  static const Duration _initial = Duration(minutes: 20);

  Duration _selected = _initial;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter time'),
      content: SizedBox(
        width: 280,
        height: 180,
        child: CupertinoTimerPicker(
          mode: CupertinoTimerPickerMode.hm,
          initialTimerDuration: _initial,
          onTimerDurationChanged: (Duration value) {
            setState(() => _selected = value);
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _selected == Duration.zero
              ? null
              : () => Navigator.pop(context, _selected),
          child: const Text('OK'),
        ),
      ],
    );
  }
}