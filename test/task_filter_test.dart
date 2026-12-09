import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  late TasksViewModel model;

  setUp(() async {
    model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Estudiar Flutter',
          description: '',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        const Task(
          id: 2,
          title: 'Entregar informe',
          description: '',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        const Task(
          id: 3,
          title: 'Repasar flutter y Dart',
          description: '',
          priority: 'Baja',
          isCompleted: true,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();
  });

  test('busca por título sin distinguir mayúsculas', () {
    model.setQuery('FLUTTER');
    expect(model.visibleTasks.length, 2);
  });

  test('Solo pendientes oculta las completadas', () {
    model.setOnlyPending(true);
    expect(model.visibleTasks.length, 1);
    expect(model.visibleTasks.first.id, 1);
  });

  test('combina texto y estado, y limpiar recupera todo', () {
    model.setQuery('flutter');
    model.setOnlyPending(true);
    expect(model.visibleTasks.length, 1);

    model.clearFilters();
    expect(model.visibleTasks.length, 3);
    expect(model.query, '');
    expect(model.onlyPending, isFalse);
  });

  test('filtrar no elimina datos de la lista original', () {
    model.setQuery('zzz');
    expect(model.visibleTasks, isEmpty);
    expect(model.tasks.length, 3);
  });
}
