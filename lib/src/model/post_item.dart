enum TodoStatus {
  todo,
  onProgress,
  done
}

class PostItem {
  String id;
  String title;
  String poster;
  String content;
  DateTime date;

  PostItem({
    this.id ='',
    required this.title,
    required this.poster,
    required this.content,
    required this.date,
  });
}
