import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
  });

  test('guarda el mensaje cuando la carga falla', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );

    await model.loadTasks();

    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isEmpty, isFalse);
    expect(model.tasks, isEmpty);
    expect(model.isLoading, isFalse);
  });

  test('carga las tareas del repositorio', () async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Estudiar Flutter',
          description: 'Repasar pruebas',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );

    await model.loadTasks();

    expect(model.tasks.length, 1);
    expect(model.tasks.first.title, 'Estudiar Flutter');
    expect(model.errorMessage, isNull);
  });
}
