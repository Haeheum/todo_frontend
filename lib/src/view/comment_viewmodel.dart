import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:todo_frontend/src/data/auth_repository.dart';

import '../data/comment_repository.dart';
import '../model/comment.dart';

class CommentViewModel extends ChangeNotifier {
  CommentViewModel({
    required AuthRepository authRepository,
    required CommentRepository commentRepository,
  }) : _commentRepository = commentRepository,
       _authRepository = authRepository {
    _commentRepository.addListener(_onCommentRepositoryChange);
  }

  final _log = Logger('CommentViewModel');
  final AuthRepository _authRepository;
  final CommentRepository _commentRepository;

  List<Comment> get comments => _commentRepository.comments;

  bool get hasMorePages => _commentRepository.hasMorePages;

  void _onCommentRepositoryChange() {
    notifyListeners();
    _log.info('Change notified in CommentViewModel.');
  }

  Future<void> fetchNextPage() async {
    await _commentRepository.getComments(isInitial: comments.isEmpty);
  }

  Future<void> addComment({required String content}) async {
    await _commentRepository.addComment(
      comment: Comment(
        commenter: _authRepository.currentUser == null
            ? 'guest'
            : _authRepository.currentUser!.name,
        content: content,
        date: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _commentRepository.removeListener(_onCommentRepositoryChange);
    super.dispose();
  }
}
