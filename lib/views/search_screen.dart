import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true, // Tự động hiện bàn phím
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Nhập tên thành phố...",
            hintStyle: TextStyle(color: Colors.white30),
            border: InputBorder.none,
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              Navigator.pop(context, value); // Trả kết quả về trang Home
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.blueAccent),
            onPressed: () {
              if (_controller.text.isNotEmpty) {
                Navigator.pop(context, _controller.text);
              }
            },
          ),
        ],
      ),
      body: const Center(
        child: Text(
          "Nhập tên thành phố và nhấn Enter",
          style: TextStyle(color: Colors.white24),
        ),
      ),
    );
  }
}
