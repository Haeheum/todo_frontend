class PostItem {
  final String id;
  final String title;
  final String poster;
  final String content;
  final DateTime date;

  PostItem({
    this.id = '',
    required this.title,
    required this.poster,
    required this.content,
    required this.date,
  });

  factory PostItem.fromJson(Map<String, dynamic> json) {
    return PostItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String,
      poster: json['poster'] as String,
      content: json['content'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'poster': poster,
      'content': content,
      'date': date.toIso8601String(),
    };
  }
}