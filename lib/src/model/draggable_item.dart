import 'post_item.dart';

enum TodoStatus {
  todo,
  onProgress,
  done
}

class DraggableItem {
  final PostItem item;
  final TodoStatus status;

  DraggableItem(this.item, this.status);


  Map<String, dynamic> toJson() {
    return {
      'item': item.toJson(),
      'todoStatus': status.name,
    };
  }
}