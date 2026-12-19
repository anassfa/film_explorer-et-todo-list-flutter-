
import 'package:flutter/material.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController _taskController = TextEditingController();

  final List<Map<String, dynamic>> _tasks = [];

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  // Ajouter une tâche
  void _addTask() {
    final taskName = _taskController.text.trim();

    if (taskName.isEmpty) {
      return;
    }

    setState(() {
      _tasks.add({
        'title': taskName,
        'isDone': false,
      });
    });

    _taskController.clear();
  }

  // Modifier l'état d'une tâche
  void _toggleTask(int index, bool? value) {
    setState(() {
      _tasks[index]['isDone'] = value ?? false;
    });
  }

  // Supprimer une tâche
  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final completedTasks =
        _tasks.where((task) => task['isDone'] == true).length;

    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            'Mes tâches',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$completedTasks / ${_tasks.length} tâches terminées',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),

          // Champ de saisie et bouton Ajouter
          Row(
            children: [

              Expanded(
                child: TextField(
                  controller: _taskController,
                  style: const TextStyle(color: Colors.white),

                  decoration: InputDecoration(
                    hintText: 'Nouvelle tâche...',
                    hintStyle: const TextStyle(
                      color: Colors.white54,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF202030),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onSubmitted: (_) => _addTask(),
                ),
              ),

              const SizedBox(width: 10),

              IconButton.filled(
                onPressed: _addTask,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(50, 50),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Liste des tâches
          Expanded(
            child: _tasks.isEmpty

                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist,
                          size: 70,
                          color: Colors.white38,
                        ),

                        SizedBox(height: 15),

                        Text(
                          'Aucune tâche pour le moment',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )

                : ListView.builder(
                    itemCount: _tasks.length,

                    itemBuilder: (context, index) {
                      final task = _tasks[index];

                      return Card(
                        color: const Color(0xFF202030),
                        margin: const EdgeInsets.only(bottom: 10),

                        child: ListTile(
                          leading: Checkbox(
                            value: task['isDone'],
                            activeColor: Colors.deepPurpleAccent,

                            onChanged: (value) {
                              _toggleTask(index, value);
                            },
                          ),

                          title: Text(
                            task['title'],
                            style: TextStyle(
                              color: task['isDone']
                                  ? Colors.white54
                                  : Colors.white,
                              decoration: task['isDone']
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),

                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),

                            onPressed: () {
                              _deleteTask(index);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
