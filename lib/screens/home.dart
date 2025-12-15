import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants/colors.dart';
import '../widgets/todo_item.dart';
import 'menu_page.dart';
import 'calendar_page.dart';
import 'profile_page.dart';
import '../model/todo.dart';


class Home extends StatefulWidget {
  final String username;

  const Home({super.key, required this.username});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;
  List<ToDo> _todoList = [];
  List<ToDo> _foundToDo = [];
  final TextEditingController _todoController = TextEditingController();
  final String apiUrl = "http://localhost/todo_api";

  @override
  void initState() {
    super.initState();
    _fetchToDos();
  }

  Future<void> _fetchToDos() async {
    final response = await http.get(Uri.parse('$apiUrl/get_todos.php'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        _todoList = data.map((json) => ToDo.fromJson(json)).toList();
        _foundToDo = List.from(_todoList);
      });
    }
  }

  Future<void> _addToDoItem(String text) async {
    if (text.isEmpty) return;
    final response = await http.post(
      Uri.parse('$apiUrl/add_todo.php'),
      body: {'todoText': text},
      );
      
      if (response.statusCode == 200) {
        _todoController.clear();
        _fetchToDos(); // refresh list dari database
        } else {
          print("Error: ${response.statusCode}");
          }
          }


  Future<void> _deleteToDoItem(String id) async {
    await http.post(Uri.parse('$apiUrl/delete_todo.php'), body: {'id': id});
    _fetchToDos();
  }

  Future<void> _toggleToDoStatus(ToDo todo) async {
    await http.post(Uri.parse('$apiUrl/update_todo.php'),
        body: {'id': todo.id, 'isDone': todo.isDone ? '0' : '1'});
    _fetchToDos();
  }

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: AppBar(
        backgroundColor: tdBGColor,
        elevation: 0,
        title: Text(
          _getTitle(),
          style: const TextStyle(
            color: tdBlack,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: _showAddTodoDialog,
              backgroundColor: tdBlue,
              child: const Icon(Icons.add, size: 30),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: tdBlue,
        unselectedItemColor: tdGrey,
        showUnselectedLabels: true,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.checklist), label: 'Tugas'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Kalender'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Menu';
      case 1:
        return 'Daftar Tugas';
      case 2:
        return 'Kalender';
      case 3:
        return 'Profil';
      default:
        return 'ToDo App';
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const MenuPage();
      case 1:
        return _buildToDoPage();
      case 2:
        return const CalendarPage();
      case 3:
        return ProfilePage(username: widget.username);
      default:
        return const SizedBox();
    }
  }

  Widget _buildToDoPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),
          const SizedBox(height: 20),
          const Text(
            'Daftar ToDo',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _foundToDo.isEmpty
                ? const Center(child: Text('Belum ada ToDo'))
                : ListView(
                    children: _foundToDo.map((todo) {
                      return ToDoItem(
                        todo: todo,
                        onToDoChanged: _toggleToDoStatus,
                        onDeleteItem: _deleteToDoItem,
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddTodoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Tambah ToDo Baru'),
        content: TextField(
          controller: _todoController,
          decoration: const InputDecoration(
            hintText: 'Tulis sesuatu...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _todoController.clear();
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _addToDoItem(_todoController.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: tdBlue),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _runFilter(String keyword) {
    setState(() {
      _foundToDo = keyword.isEmpty
          ? List.from(_todoList)
          : _todoList
              .where((todo) =>
                  todo.todoText.toLowerCase().contains(keyword.toLowerCase()))
              .toList();
    });
  }

  Widget searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        onChanged: _runFilter,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search, color: tdBlack, size: 20),
          border: InputBorder.none,
          hintText: 'Cari ToDo...',
          hintStyle: TextStyle(color: tdGrey),
        ),
      ),
    );
  }
}
