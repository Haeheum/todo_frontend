import 'package:flutter/cupertino.dart';
import 'package:logging/logging.dart';
import 'package:todo_frontend/src/utils/constants.dart';

import '../model/comment.dart';
import '../utils/result.dart';
import 'api_client.dart';

class CommentRepository extends ChangeNotifier{
  CommentRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;
  final _log = Logger('CommentRepository');

  final List<Comment> _comments = [];
  int _currentPage = 0;
  int _totalPages = 1;


  List<Comment> get comments => _comments;
  bool get hasMorePages => _currentPage < _totalPages;

  Future<Result<void>> getComments({bool isInitial = false}) async {

    if (!isInitial && !hasMorePages) {
      _log.info('No more pages to load.');
      return const Result.ok(null);
    }

    try {
      final nextPage = isInitial ? 0 : _currentPage;

      final result = await _apiClient.getComments(page: nextPage, size: kPageSize);

      switch (result) {
        case Ok<PaginatedComments>():
          if (isInitial) {
            _comments.clear();
          }

          _comments.addAll(result.value.comments);
          _currentPage = result.value.currentPage + 1;
          _totalPages = result.value.totalPages;

          _log.info('Comments loaded. Total: ${_comments.length}, Current Page: ${_currentPage - 1}');
          notifyListeners();
          return const Result.ok(null);

        case Error<PaginatedComments>():
          _log.warning('Failed to fetch comments: ${result.error}');

          return Result.error(result.error);
      }
    } on Exception catch (e) {
      _log.severe('Exception during comment fetch: $e');
      return Result.error(e);
    }
  }


  Future<Result<void>> addComment({
    required Comment comment,
  }) async {
    _log.info('Adding comment');
    return _apiClient.addComment( comment);
  }
}