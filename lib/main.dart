import 'package:flutter/material.dart';
import 'models.dart';

void main() => runApp(const TodoApp());

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Список дел',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------------- ГЛАВНЫЙ ЭКРАН ----------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [];
  SortCriteria _sortCriteria = SortCriteria.byDate;
  FilterStatus _filterStatus = FilterStatus.all;

  // Добавление задачи
  void _addTask(String title, int importance) {
    setState(() {
      _tasks.add(Task(title: title, importance: importance, createdAt: DateTime.now()));
    });
  }

  // Удаление задачи
  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
  }

  // Переключение статуса выполнения
  void _toggleTask(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
    });
  }

  // Редактирование задачи
  void _editTask(String id, String newTitle, int newImportance) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.title = newTitle;
      task.importance = newImportance;
    });
  }

  // Получение отсортированного и отфильтрованного списка
  List<Task> get _processedTasks {
    List<Task> filtered;

    switch (_filterStatus) {
      case FilterStatus.completed:
        filtered = _tasks.where((t) => t.isCompleted).toList();
        break;
      case FilterStatus.incomplete:
        filtered = _tasks.where((t) => !t.isCompleted).toList();
        break;
      default:
        filtered = List.from(_tasks);
    }

    switch (_sortCriteria) {
      case SortCriteria.byDate:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortCriteria.byImportance:
        filtered.sort((a, b) => b.importance.compareTo(a.importance));
        break;
      case SortCriteria.byTitle:
        filtered.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }

    return filtered;
  }

  void _showAddEditDialog({String? editId}) {
    String? initialTitle;
    int initialImportance = 3;

    if (editId != null) {
      final task = _tasks.firstWhere((t) => t.id == editId);
      initialTitle = task.title;
      initialImportance = task.importance;
    }

    final titleCtrl = TextEditingController(text: initialTitle);
    int importance = initialImportance;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(editId == null ? 'Новая задача' : 'Редактировать'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Текст задачи',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Важность: '),
                  Expanded(
                    child: Slider(
                      value: importance.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: importance.toString(),
                      onChanged: (v) => setDialogState(() => importance = v.round()),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _importanceColor(importance).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '⭐' * importance,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  if (editId == null) {
                    _addTask(titleCtrl.text.trim(), importance);
                  } else {
                    _editTask(editId, titleCtrl.text.trim(), importance);
                  }
                  Navigator.pop(ctx);
                }
              },
              child: Text(editId == null ? 'Добавить' : 'Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Color _importanceColor(int imp) {
    switch (imp) {
      case 5:
        return Colors.red;
      case 4:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 2:
        return Colors.lightGreen;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _processedTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Список дел'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Панель сортировки и фильтрации
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
            child: Row(
              children: [
                // Фильтр
                SegmentedButton<FilterStatus>(
                  segments: const [
                    ButtonSegment(value: FilterStatus.all, label: Text('Все')),
                    ButtonSegment(value: FilterStatus.incomplete, label: Text('Активные')),
                    ButtonSegment(value: FilterStatus.completed, label: Text('Готово')),
                  ],
                  selected: {_filterStatus},
                  onSelectionChanged: (s) => setState(() => _filterStatus = s.first),
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12)),
                  ),
                ),
                const Spacer(),
                // Сортировка
                PopupMenuButton<SortCriteria>(
                  tooltip: 'Сортировка',
                  icon: const Icon(Icons.sort),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  initialValue: _sortCriteria,
                  onSelected: (v) => setState(() => _sortCriteria = v),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: SortCriteria.byDate, child: Text('По дате')),
                    PopupMenuItem(value: SortCriteria.byImportance, child: Text('По важности')),
                    PopupMenuItem(value: SortCriteria.byTitle, child: Text('По алфавиту')),
                  ],
                ),
              ],
            ),
          ),
          // Список задач
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.task_alt, size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          _tasks.isEmpty ? 'Список пуст.\nДобавьте первую задачу!' : 'Нет задач с таким статусом.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: tasks.length,
                    itemBuilder: (ctx, i) {
                      final task = tasks[i];
                      return Card(
                        elevation: task.isCompleted ? 0 : 2,
                        color: task.isCompleted
                            ? Theme.of(context).colorScheme.surfaceContainerHighest
                            : Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (_) => _toggleTask(task.id),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: task.isCompleted ? Colors.grey : null,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Text(
                                '⭐' * task.importance,
                                style: const TextStyle(fontSize: 12),
                              ),
                              const Spacer(),
                              Text(
                                '${task.createdAt.day}.${task.createdAt.month}.${task.createdAt.year}',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.grey.shade600, size: 20),
                                onPressed: () => _showAddEditDialog(editId: task.id),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
                                onPressed: () => _deleteTask(task.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}