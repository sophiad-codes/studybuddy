import 'package:flutter/material.dart';
import 'package:studybuddy/models/task.dart';
import 'package:studybuddy/widgets/task_list_tile.dart';
import 'package:intl/intl.dart';
import 'package:studybuddy/widgets/focus_goal_bar.dart';

class Home extends StatefulWidget {
  Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final taskList = Task.taskList();

  @override
  Widget build (BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(DateFormat('EEEE, MMM d').format(DateTime.now()).toUpperCase()),
                        Text('Hey, User!'),
                      ],
                    ),
                    Stack (
                      children: [
                        CircleAvatar(
                          radius: 30,
                          child: Text('U'),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text("START A SESSION"),
                              Text('Start a session?'),
                            ],
                          ),
                          Icon(Icons.edit),
                        ],
                      ),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: (){}, 
                        icon: Icon(Icons.add),
                        label: Text("Create Study Session")
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(
                    bottom: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Today's Tasks"),
                      Container(
                        child: ElevatedButton(
                          child: Icon(Icons.add_circle),
                          onPressed: () => _addTask(),
                          style: ElevatedButton.styleFrom(
                            iconColor: const Color(0xFFE97868) 
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                for (Task task in taskList) 
                  TaskItem(
                    task: task,
                    onTaskChanged: _handleTaskCompletion,
                ),
                FocusGoalBar(focusMinutes: 50, goalMinutes: 90),
              ],
            ),
        ),
      ),
    );
  }

  /** TODO: Implement adding task Functionality 
  *  The user should be able to: 
  *  Choose Name of Task (string)
  *  Should add a pop up dialog with text field label and 
  *  and description
  *  Task should be presented as a list (use list tiles)
  *
  * 
  */

  void _handleTaskCompletion(Task task) {
    setState(() {
      task.isDone = !task.isDone; 
    });
  }

Future<void> _addTask() async {
  final formKey = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('New Task'),
      content: Form(
        key: formKey,
        child: TextFormField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Task Title'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a title';
            }
            return null;
          },
          onSaved: (value) {
            if (value != null) {
              setState(() {
                taskList.add(
                  Task(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    taskTitle: value.trim(),
                  ),
                );
              });
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final state = formKey.currentState;
            if (state != null && state.validate()) {
              state.save();
              Navigator.pop(dialogContext);
            }
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
}