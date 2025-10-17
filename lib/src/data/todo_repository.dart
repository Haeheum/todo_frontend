import 'package:todo_frontend/src/model/post_item.dart';

import '../utils/result.dart';

class ToDoRepository {
  // todo
  Future<Result<List<PostItem>>> getListByStatus(TodoStatus status) {
    throw UnimplementedError();
  }

  Future<Result<void>> addItem(TodoStatus status, PostItem item) {
    throw UnimplementedError();
  }

  Future<Result<void>> updateItem(TodoStatus status, PostItem item) {
    throw UnimplementedError();
  }

  Future<Result<void>> deleteItem(TodoStatus status, String id) {
    throw UnimplementedError();
  }

  Future<Result<void>> moveItem(
    String id,
    TodoStatus moveFrom,
    TodoStatus moveTo,
    int newIndex,
  ) {
    throw UnimplementedError();
  }
}
