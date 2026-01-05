import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Thêm dòng này
import 'firebase_options.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart'; // Thêm import màn hình đăng nhập

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App Firebase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // SỬA Ở ĐÂY: Sử dụng StreamBuilder để tự động điều hướng
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Nếu đang kiểm tra trạng thái (đang tải)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Nếu đã có dữ liệu người dùng (đã đăng nhập)
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Nếu chưa đăng nhập
          return const LoginScreen();
        },
      ),
    );
  }
}
