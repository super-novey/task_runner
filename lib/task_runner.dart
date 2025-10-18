import 'dart:async';
import 'dart:collection';

import 'task_result.dart';
export 'task_result.dart';

typedef FutureFunction<T> = Future<T> Function();

class Task<T> {
  final String id;
  final FutureFunction<T> run;

  const Task({required this.id, required this.run});
}

class TaskRunner<T> {
  final StreamController<TaskResult<T>> _streamController = StreamController();
  final Queue<Task<T>> _queue;

  final int concurrency;
  int _runnerCount = 0;
  bool _stopped = false;

  final bool _stayAlive;

  final void Function()? onFinish;

  TaskRunner({
    required this.concurrency,
    List<Task<T>>? initialTasks,
    bool? stayAlive,
    this.onFinish,
  }) : _queue = Queue()..addAll(initialTasks ?? []),
       _stayAlive = stayAlive ?? initialTasks == null || initialTasks.isEmpty {
    _fireRunners();
  }

  void add(Task<T> task) {
    _queue.add(task);
    _fireRunners();
  }

  void addAll(Iterable<Task<T>> iterable) {
    _queue.addAll(iterable);
    _fireRunners();
  }

  void stop() {
    _stopped = true;
  }

  Stream<TaskResult<T>> get stream => _streamController.stream;

  void _fireRunners() {
    while (_queue.isNotEmpty &&
        _runnerCount < concurrency &&
        !_streamController.isClosed) {
      _runnerCount++;

      unawaited(
        _runner(
          onFinish: () {
            _runnerCount--;
            if (_stopped || (_runnerCount == 0 && !_stayAlive)) {
              _streamController.close();
              onFinish?.call();
            }
          },
        ),
      );
    }
  }

  Future<void> _runner({required void Function() onFinish}) async {
    while (_queue.isNotEmpty) {
      final task = _queue.removeFirst();
      try {
        final T data = await task.run();
        _streamController.add(TaskResult<T>(task.id, data));
      } catch (error, stackTrace) {
        // Surface task errors to the stream without terminating the runner.
        _streamController.addError(error, stackTrace);
      }
    }
    onFinish();
  }

  int get queueLength => _queue.length;
  int get runnerCount => _runnerCount;
  bool get isStopped => _stopped;
}
