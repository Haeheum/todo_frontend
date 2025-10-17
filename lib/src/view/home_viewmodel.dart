import 'package:flutter/cupertino.dart';
import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';

import '../data/todo_repository.dart';
import '../model/post_item.dart';
import '../utils/result.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required ToDoRepository todoRepository})
    : toDoRepository = todoRepository;

  final _log = Logger('HomeViewModel');
  final ToDoRepository toDoRepository;

  List<PostItem> todoList = [];
  List<PostItem> onProgressList = [];
  List<PostItem> doneList = [];

  Future<Result<List<PostItem>>> loadListByStatus({
    required TodoStatus status,
  }) async {
    final result = await toDoRepository.getListByStatus(status);
    switch (result) {
      case Ok():
        switch (status) {
          case TodoStatus.todo:
            todoList.clear();
            todoList.addAll(result.value);
          case TodoStatus.onProgress:
            onProgressList.clear();
            onProgressList.addAll(result.value);
          case TodoStatus.done:
            doneList.clear();
            doneList.addAll(result.value);
        }
        notifyListeners();
        _log.fine('List (${result.value.length}) loaded');
      case Error():
        _log.warning('Failed to load $status List', result.error);
    }
    return result;
  }

  Future<Result<void>> addItem({
    TodoStatus status = TodoStatus.todo,
    required String title,
    required String poster,
    String content = '',
    required DateTime date,
  }) async {
    final newItem = PostItem(
      title: title,
      poster: poster,
      content: content,
      date: date,
      id: Uuid().v4(),
    );

    late final Result<void> result;
    switch (status) {
      case TodoStatus.todo:
        result = await toDoRepository.addItem(TodoStatus.todo, newItem);
      case TodoStatus.onProgress:
        result = await toDoRepository.addItem(TodoStatus.onProgress, newItem);
      case TodoStatus.done:
        result = await toDoRepository.addItem(TodoStatus.done, newItem);
    }

    switch (result) {
      case Ok():
        _log.fine('Item ($newItem) added');
        switch (status) {
          case TodoStatus.todo:
            todoList.add(newItem);
          case TodoStatus.onProgress:
            onProgressList.add(newItem);
          case TodoStatus.done:
            doneList.add(newItem);
        }
        notifyListeners();
      case Error():
        _log.warning('Failed to add Item', result.error);
    }

    return result;
  }

  Future<Result<void>> updateItem({
    required TodoStatus status,
    required String id,
    required String title,
    required String poster,
    String content = '',
    required DateTime date,
  }) async {
    final newItem = PostItem(
      id: id,
      title: title,
      poster: poster,
      content: content,
      date: date,
    );

    late final Result<void> result;
    switch (status) {
      case TodoStatus.todo:
        result = await toDoRepository.updateItem(TodoStatus.todo, newItem);
      case TodoStatus.onProgress:
        result = await toDoRepository.updateItem(
          TodoStatus.onProgress,
          newItem,
        );
      case TodoStatus.done:
        result = await toDoRepository.updateItem(TodoStatus.done, newItem);
    }

    switch (result) {
      case Ok():
        _log.fine('Item ($newItem) updated');

        final targetList = switch (status) {
          TodoStatus.todo => todoList,
          TodoStatus.onProgress => onProgressList,
          TodoStatus.done => doneList,
        };

        final index = targetList.indexWhere((element) => element.id == id);
        if (index != -1) {
          targetList[index] = newItem;
        }

        notifyListeners();
      case Error():
        _log.warning('Failed to update Item', result.error);
    }

    return result;
  }

  Future<Result<void>> deleteItem({
    required TodoStatus status,
    required String id,
  }) async {
    final result = await toDoRepository.deleteItem(status, id);
    switch (result) {
      case Ok():
        _log.fine('Item ($id) deleted');
        final targetList = switch (status) {
          TodoStatus.todo => todoList,
          TodoStatus.onProgress => onProgressList,
          TodoStatus.done => doneList,
        };

        targetList.removeWhere((element) => element.id == id);
        notifyListeners();
      case Error():
        _log.warning('Failed to delete Item', result.error);
    }
    return result;
  }

  Future<Result<void>> moveItem(
    PostItem item,
    TodoStatus moveFrom,
    TodoStatus moveTo,
    int newIndex,
  ) async {
    final result = await toDoRepository.moveItem(
      item.id,
      moveFrom,
      moveTo,
      newIndex,
    );
    switch (result) {
      case Ok():
        _log.fine('Item (${item.id}) moved from $moveFrom to $moveTo');

        final fromList = switch (moveFrom) {
          TodoStatus.todo => todoList,
          TodoStatus.onProgress => onProgressList,
          TodoStatus.done => doneList,
        };
        final toList = switch (moveTo) {
          TodoStatus.todo => todoList,
          TodoStatus.onProgress => onProgressList,
          TodoStatus.done => doneList,
        };

        fromList.remove(item);
        toList.insert(newIndex, item);

        notifyListeners();
      case Error():
        _log.warning('Failed to move Item', result.error);
    }
    return result;
  }
}
