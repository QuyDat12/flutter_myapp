import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controller cho các ô nhập liệu
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  // Hàm xử lý đăng ký
  Future<void> _handleRegister() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 1. Kiểm tra đầu vào cơ bản
    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showError("Vui lòng điền đầy đủ tất cả các trường.");
      return;
    }

    if (password != confirmPassword) {
      _showError("Mật khẩu xác nhận không khớp.");
      return;
    }

    if (password.length < 6) {
      _showError("Mật khẩu phải có ít nhất 6 ký tự.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Tạo Email giả lập từ Username (để dùng Firebase Auth)
      // Ví dụ: 'dat123' thành 'dat123@weatherapp.com'
      final String fakeEmail = "$username@weatherapp.com";

      // 3. Đăng ký tài khoản trên Firebase Authentication
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: fakeEmail, password: password);

      // 4. Lưu tên đăng nhập thực tế vào Cloud Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'username': username,
            'uid': userCredential.user!.uid,
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      // Thông báo thành công và quay lại trang đăng nhập
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đăng ký thành công! Hãy đăng nhập.")),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String message = "Đã xảy ra lỗi.";
      if (e.code == 'email-already-in-use') {
        message = "Tên đăng nhập này đã tồn tại.";
      }
      _showError(message);
    } catch (e) {
      _showError("Lỗi hệ thống: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Text(
              "Tạo tài khoản",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildTextField(
                        "Tên đăng nhập",
                        Icons.person_outline,
                        _usernameController,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        "Mật khẩu",
                        Icons.lock_outline,
                        _passwordController,
                        isPassword: true,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        "Xác nhận mật khẩu",
                        Icons.lock_reset,
                        _confirmPasswordController,
                        isPassword: true,
                      ),
                      const SizedBox(height: 40),

                      // Nút Đăng ký với hiệu ứng Loading
                      _isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _handleRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF11998e),
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 5,
                              ),
                              child: const Text(
                                "ĐĂNG KÝ NGAY",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Đã có tài khoản? Đăng nhập",
                          style: TextStyle(
                            color: Color(0xFF11998e),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF11998e)),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF11998e), width: 1),
        ),
      ),
    );
  }
}
