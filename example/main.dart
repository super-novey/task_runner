import 'dart:async';

import 'package:task_runner/task_runner.dart';

Future<void> main() async {
  final tasks = <Task<int>>[
    Task<int>(
      id: 'a',
      run: () async {
        await Future.delayed(const Duration(milliseconds: 250));
        return 1;
      },
    ),
    Task<int>(
      id: 'b',
      run: () async {
        await Future.delayed(const Duration(milliseconds: 100));
        return 2;
      },
    ),
    Task<int>(
      id: 'c',
      run: () async {
        await Future.delayed(const Duration(milliseconds: 50));
        return 3;
      },
    ),
  ];

  final runner = TaskRunner<int>(concurrency: 2, initialTasks: tasks);

  final completer = Completer<void>();

  final sub = runner.stream.listen(
    (TaskResult<int> result) {
      print('Task ${result.id} finished with ${result.data}');
    },
    onError: (e, st) => print('Task error: $e'),
    onDone: () => completer.complete(),
  );

  await completer.future;
  await sub.cancel();
}
