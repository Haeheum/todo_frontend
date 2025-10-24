class Comment {
  final String id;
  final String commenter;
  final String content;
  final DateTime date;

  Comment({
    this.id = '',
    required this.commenter,
    required this.content,
    required this.date,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      commenter: json['commenter'],
      content: json['content'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'commenter': commenter,
      'content': content,
      'date': date.toIso8601String(),
    };
  }
}

class PaginatedComments {
  final List<Comment> comments;
  final int currentPage;
  final int totalPages;
  final int totalElements;

  PaginatedComments({
    required this.comments,
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
  });
}