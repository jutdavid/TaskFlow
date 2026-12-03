import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>(
        create: (_) => TasksViewModel(FakeTaskRepository([])),
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título para tu tarea.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets('lista muestra error y botón Reintentar', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        failure: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
