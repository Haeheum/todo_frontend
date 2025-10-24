import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/comment.dart';
import '../model/draggable_item.dart';
import '../model/post_item.dart';
import '../utils/constants.dart';
import '../utils/result.dart';

class ApiClient {
  ApiClient({String? host, int? port, http.Client? client})
    : _baseUrl = 'http://${host ?? 'localhost'}:${port ?? 8080}',
      _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  final _headers = const {'Content-Type': 'application/json'};

  Future<Result<List<PostItem>>> getListByStatus(TodoStatus status) async {
    try {
      final uri = Uri.parse('$_baseUrl/todos/${status.name}');
      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final postItems = jsonList
            .map((json) => PostItem.fromJson(json as Map<String, dynamic>))
            .toList();

        return Result.ok(postItems);
      } else if (response.statusCode == 204) {
        return const Result.ok([]);
      } else {
        return Result.error(
          Exception(
            'Failed to fetch list: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<void>> addItem(TodoStatus status, PostItem item) async {
    DraggableItem draggableItem = DraggableItem(item, status);
    try {
      final uri = Uri.parse('$_baseUrl/todos/${status.name}');
      final response = await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(draggableItem.toJson()),
      );

      if (response.statusCode == 201) {
        return const Result.ok(null);
      } else {
        return Result.error(
          Exception(
            'Failed to add item: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<void>> updateItem(TodoStatus status, PostItem item) async {
    DraggableItem draggableItem = DraggableItem(item, status);
    try {
      final uri = Uri.parse('$_baseUrl/todos/${status.name}/${item.id}');
      final response = await _client.put(
        uri,
        headers: _headers,
        body: jsonEncode(draggableItem.toJson()),
      );

      if (response.statusCode == 200) {
        return const Result.ok(null);
      } else {
        return Result.error(
          Exception(
            'Failed to update item: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<void>> deleteItem(TodoStatus status, String id) async {
    try {
      final uri = Uri.parse('$_baseUrl/todos/${status.name}/$id');
      final response = await _client.delete(uri);

      if (response.statusCode == 204 || response.statusCode == 200) {
        return const Result.ok(null);
      } else {
        return Result.error(
          Exception(
            'Failed to delete item: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<void>> moveItem(
    String id,
    TodoStatus moveFrom,
    TodoStatus moveTo,
    int newIndex,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/todos/move/$id');
      final response = await _client.patch(
        uri,
        headers: _headers,
        body: jsonEncode({
          'moveFromStatus': moveFrom.name,
          'moveToStatus': moveTo.name,
          'newIndex': newIndex,
        }),
      );

      if (response.statusCode == 200) {
        return const Result.ok(null);
      } else {
        return Result.error(
          Exception(
            'Failed to move item: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<PaginatedComments>> getComments({
    int page = 0,
    int size = kPageSize,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/comment')
          .replace(queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      });

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        final comments = (jsonResponse['comments'] as List<dynamic>)
            .map((json) => Comment.fromJson(json as Map<String, dynamic>))
            .toList();

        return Result.ok(
          PaginatedComments(
            comments: comments,
            currentPage: jsonResponse['currentPage'] as int,
            totalPages: jsonResponse['totalPages'] as int,
            totalElements: jsonResponse['totalElements'] as int,
          ),
        );
      } else if (response.statusCode == 204) {
        return Result.ok(PaginatedComments(
          comments: [],
          currentPage: 0,
          totalPages: 0,
          totalElements: 0,
        ));
      } else {
        return Result.error(
          Exception(
            'Failed to fetch comments: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<void>> addComment(Comment comment) async {
    try {
      final uri = Uri.parse('$_baseUrl/comment');
      final response = await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(comment.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return const Result.ok(null);
      } else {
        return Result.error(
          Exception(
            'Failed to add comment: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }
}
