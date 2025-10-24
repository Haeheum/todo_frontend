import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:todo_frontend/src/data/api_client.dart';
import 'package:todo_frontend/src/data/auth_api_client.dart';
import 'package:todo_frontend/src/data/auth_repository.dart';
import 'package:todo_frontend/src/data/comment_repository.dart';
import 'package:todo_frontend/src/data/todo_repository.dart';
import 'package:todo_frontend/src/utils/constants.dart';
import 'package:todo_frontend/src/view/auth_viewmodel.dart';
import 'package:todo_frontend/src/view/comment_viewmodel.dart';
import 'package:todo_frontend/src/view/home_screen.dart';
import 'package:todo_frontend/src/view/home_viewmodel.dart';

void main() {

  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    debugPrint('[${record.loggerName}]${record.level.name}: ${record.message}');
  });

  final apiClient = ApiClient();
  final authApiClient = AuthApiClient();

  final authRepository = AuthRepository(authApiClient: authApiClient);
  final commentRepository = CommentRepository(apiClient: apiClient);
  final todoRepository = TodoRepository(apiClient: apiClient);

  final authViewModel = AuthViewModel(authRepository: authRepository);
  final commentViewModel = CommentViewModel(
    commentRepository: commentRepository,
    authRepository: authRepository,
  );
  final homeViewModel = HomeViewModel(todoRepository: todoRepository);
  runApp(
    MyApp(
      authViewModel: authViewModel,
      commentViewModel: commentViewModel,
      homeViewModel: homeViewModel,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.authViewModel,
    required this.commentViewModel,
    required this.homeViewModel,
  });

  final AuthViewModel authViewModel;
  final CommentViewModel commentViewModel;
  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppTitle,
      home: HomeScreen(
        homeViewModel: homeViewModel,
        authViewModel: authViewModel,
        commentViewModel: commentViewModel,
      ),
    );
  }
}
