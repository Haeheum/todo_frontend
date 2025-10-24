import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../model/draggable_item.dart';
import '../model/post_item.dart';
import '../utils/constants.dart';
import 'auth_viewmodel.dart';
import 'comment_viewmodel.dart';
import 'home_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  final HomeViewModel homeViewModel;
  final AuthViewModel authViewModel;
  final CommentViewModel commentViewModel;

  const HomeScreen({
    super.key,
    required this.homeViewModel,
    required this.authViewModel,
    required this.commentViewModel,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late double _cardWidth;

  @override
  void initState() {
    super.initState();

  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cardWidth = (MediaQuery.sizeOf(context).width - 30) / 4;
  }

  @override
  Widget build(BuildContext context) {
    final homeVM = widget.homeViewModel;
    final authVM = widget.authViewModel;
    final commentVM = widget.commentViewModel;

    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () {
              if (authVM.isLoggedIn) {
                authVM.logout();
              } else {
                _showAuthDialog(context, isLogin: true);
              }
            },
            child: Text(authVM.isLoggedIn ? 'Logout' : 'Login / Signup'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildList(homeVM.todoList, TodoStatus.todo, 'To Do'),
                _buildList(homeVM.onProgressList, TodoStatus.onProgress, 'On Progress'),
                _buildList(homeVM.doneList, TodoStatus.done, 'Done'),
              ],
            ),
          ),
          const Divider(),
          _buildCommentView(commentVM),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context, homeVM),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(
      List<PostItem> items, TodoStatus status, String name) {
    final homeVM = widget.homeViewModel;

    return Expanded(
      child: Column(
        children: [
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: DragTarget<DraggableItem>(
                onAcceptWithDetails: (dragTargetDetails) {
                  final item = dragTargetDetails.data.item;
                  final moveFrom = dragTargetDetails.data.status;

                  final newIndex = min(
                      (dragTargetDetails.offset.dy / kCardHeight).round(),
                      items.length);

                  homeVM.moveItem(item, moveFrom, status, newIndex);
                },
                builder: (context, candidateData, rejectedData) {
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildDraggableItem(
                        item: items[index],
                        status: status,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableItem({
    required PostItem item,
    required TodoStatus status,
  }) {
    return Draggable<DraggableItem>(
      key: ValueKey(item),
      data: DraggableItem(item, status),
      feedback: _buildFeedback(item),
      childWhenDragging: SizedBox(
        height: kCardHeight,
        width: _cardWidth,
        child: Card(
          color: Colors.grey[200],
          child: const Opacity(opacity: 0),
        ),
      ),
      child: SizedBox(
        height: kCardHeight,
        width: _cardWidth,
        child: Card(
          child: ListTile(
            leading: Text(item.poster),
            title: Text(item.title),
            subtitle: Text(item.content),
            trailing: Text(item.date.toString()),
            onTap: () => _showItemDetailDialog(item: item, status: status),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedback(PostItem item) {
    return SizedBox(
      height: kCardHeight,
      width: _cardWidth,
      child: Card(
        child: ListTile(
          leading: Text(item.poster),
          title: Text(item.title),
          subtitle: Text(item.content),
          trailing: Text(item.date.toString()),
        ),
      ),
    );
  }

  Widget _buildCommentView(CommentViewModel commentVM) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comments',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.builder(
              itemCount: commentVM.comments.length,
              itemBuilder: (context, index) {
                return Text('• ${commentVM.comments[index]}');
              },
            ),
          ),
          const SizedBox(height: 8),
          // Add Comment Input
          _buildCommentInput(commentVM),
        ],
      ),
    );
  }

  Widget _buildCommentInput(CommentViewModel commentVM) {
    final TextEditingController controller = TextEditingController();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Add a comment...',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () {
            commentVM.addComment(content: controller.text);
            controller.clear();
          },
          child: const Text('Post'),
        ),
      ],
    );
  }

  void _showAddItemDialog(BuildContext context, HomeViewModel homeController) {
    final titleController = TextEditingController();
    final posterController = TextEditingController();
    final contentController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Insert Post'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: posterController,
                decoration: const InputDecoration(labelText: 'Poster', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'Content', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 300,
                width: 500,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  onDateTimeChanged: (newDate) {
                    selectedDate = newDate;
                  },
                  initialDateTime: selectedDate,
                  dateOrder: DatePickerDateOrder.ymd,
                ),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final poster = posterController.text.trim();
                final content = contentController.text.trim();

                if (title.isNotEmpty && poster.isNotEmpty && content.isNotEmpty) {
                  homeController.addItem(
                    title: title,
                    poster: poster,
                    content: content,
                    date: selectedDate,
                    status: TodoStatus.todo,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showItemDetailDialog({
    required PostItem item,
    required TodoStatus status,
  }) {
    final homeController = widget.homeViewModel;

    final titleController = TextEditingController(text: item.title);
    final posterController = TextEditingController(text: item.poster);
    final contentController = TextEditingController(text: item.content);
    DateTime selectedDate = item.date;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: posterController,
                decoration: const InputDecoration(labelText: 'Poster', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'Content', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 300,
                width: 500,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  onDateTimeChanged: (newDate) {
                    selectedDate = newDate;
                  },
                  initialDateTime: selectedDate,
                  dateOrder: DatePickerDateOrder.ymd,
                ),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                homeController.deleteItem(status: status, id: item.id);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
            ElevatedButton(
              onPressed: () {
                homeController.updateItem(
                  status: status,
                  id: item.id,
                  title: titleController.text,
                  poster: posterController.text,
                  content: contentController.text,
                  date: selectedDate,
                );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAuthDialog(BuildContext context, {required bool isLogin}) {
    final authVM = widget.authViewModel;
    final nameController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isLogin ? 'Login' : 'Sign Up'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                keyboardType: TextInputType.name,
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (isLogin) {
                  authVM.login(nameController.text, passwordController.text);
                } else {
                  authVM.signup(nameController.text, passwordController.text);
                }
                Navigator.pop(context);
              },
              child: Text(isLogin ? 'Login' : 'Sign Up'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showAuthDialog(context, isLogin: !isLogin);
              },
              child: Text(isLogin ? 'Need an account? Sign Up' : 'Have an account? Login'),
            ),
          ],
        );
      },
    );
  }
}