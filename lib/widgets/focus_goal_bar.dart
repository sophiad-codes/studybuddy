import 'package:flutter/material.dart';

class FocusGoalBar extends StatelessWidget{
  final int focusMinutes;
  final int goalMinutes;

  const FocusGoalBar({
    super.key,
    required this.focusMinutes,
    required this.goalMinutes,
  });

  double get _progress {
    if (goalMinutes <= 0) {
      return 0; 
    } 
    return focusMinutes / goalMinutes; 
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.circle),
            Text('Daily Focus Goal'),
            Text('$focusMinutes / $goalMinutes')
          ],
        ),
        SizedBox(height: 16),
        LinearProgressIndicator(
          value: _progress,
        )
      ],
    );
  }

}