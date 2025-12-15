class ToDo {
  final String id;
  final String todoText;
  bool isDone;

  ToDo({required this.id, required this.todoText, this.isDone = false});

  factory ToDo.fromJson(Map<String, dynamic> json) => ToDo(
        id: json['id'],
        todoText: json['todo_text'],
        isDone: json['is_done'] == 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'todo_text': todoText,
        'is_done': isDone ? 1 : 0,
      };
}
