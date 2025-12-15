import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/todo.dart';

class ApiService {
  final String baseUrl = "http://192.168.56.1/todo_api";

  Future<List<ToDo>> getToDos() async {
    final response =
        await http.get(Uri.parse('$baseUrl/get_todos.php'));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => ToDo.fromJson(e)).toList();
    } else {
      throw Exception('Gagal load todo');
    }
  }

  Future<void> addToDo(String text) async {
    await http.post(
      Uri.parse('$baseUrl/add_todo.php'),
      body: {'todoText': text},
    );
  }

  Future<void> updateToDo(ToDo todo) async {
    await http.post(
      Uri.parse('$baseUrl/update_todo.php'),
      body: {
        'id': todo.id,
        'isDone': todo.isDone ? '1' : '0',
      },
    );
  }

  Future<void> deleteToDo(String id) async {
    await http.post(
      Uri.parse('$baseUrl/delete_todo.php'),
      body: {'id': id},
    );
  }
}
