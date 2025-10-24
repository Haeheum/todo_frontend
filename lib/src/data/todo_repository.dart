import 'package:logging/logging.dart';

import '../model/draggable_item.dart';
import '../model/post_item.dart';
import '../utils/result.dart';
import 'api_client.dart';

class TodoRepository {
  TodoRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;
  final _log = Logger('TodoRepository');

  Future<Result<List<PostItem>>> getListByStatus({
    TodoStatus status = TodoStatus.todo, // optional, 기본값 설정
  }) async {
    _log.info('Fetching list for status: $status');
    return _apiClient.getListByStatus(status);
  }

  Future<Result<void>> addItem({
    required TodoStatus status,
    required PostItem item,
  }) async {
    _log.info('Adding item: ${item.title} to $status');
    return _apiClient.addItem(status, item);
  }

  Future<Result<void>> updateItem({
    required TodoStatus status,
    required PostItem item,
  }) async {
    _log.info('Updating item: ${item.title} in $status');
    return _apiClient.updateItem(status, item);
  }

  Future<Result<void>> deleteItem({
    required TodoStatus status,
    required String id,
  }) async {
    _log.info('Deleting item with ID: $id from $status');
    return _apiClient.deleteItem(status, id);
  }


  Future<Result<void>> moveItem({
    required String id,
    required TodoStatus moveFrom,
    required TodoStatus moveTo,
    required int newIndex,
  }) async {
    _log.info('Moving item $id from $moveFrom to $moveTo at index $newIndex');
    return _apiClient.moveItem(id, moveFrom, moveTo, newIndex);
  }
}