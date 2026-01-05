import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:my_app/views/detail_screen.dart'; // Đảm bảo đường dẫn này đúng với project của bạn
import 'package:my_app/views/search_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currentCity = "Đang xác định...";
  String temperature = "--";
  String description = "Vui lòng chờ...";
  String humidity = "0";
  String windSpeed = "0";
  bool isLoading = true;
  List<dynamic> dailyForecast = [];
  List<dynamic> fullForecastRaw = []; // Lưu toàn bộ data để truyền sang Detail

  List<String> favorites = [];
  final User? user = FirebaseAuth.instance.currentUser;
  String? displayUsername;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _fetchUserData();
    await _fetchWeatherData();
  }

  Future<void> _fetchUserData() async {
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();
      if (doc.exists) {
        setState(() {
          displayUsername = doc.data()?['username'];
          favorites = List<String>.from(doc.data()?['favorites'] ?? []);
        });
      }
    }
  }

  Future<void> _addToFavorites(String cityName) async {
    if (user != null && !favorites.contains(cityName)) {
      setState(() {
        favorites.add(cityName);
      });
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
            'favorites': FieldValue.arrayUnion([cityName]),
          });
    }
  }

  Future<void> _removeFromFavorites(String cityName) async {
    if (user != null) {
      setState(() {
        favorites.remove(cityName);
      });
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({
            'favorites': FieldValue.arrayRemove([cityName]),
          });
    }
  }

  Future<void> _fetchWeatherData({String? cityName}) async {
    try {
      setState(() => isLoading = true);
      double lat, lon;
      String name;

      if (cityName == null) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        lat = position.latitude;
        lon = position.longitude;
        List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
        name =
            placemarks[0].locality ?? placemarks[0].administrativeArea ?? "Huế";
      } else {
        List<Location> locations = await locationFromAddress(cityName);
        lat = locations[0].latitude;
        lon = locations[0].longitude;
        name = cityName;
      }

      const apiKey = "0e460abbe0dd6cb0d6af4482c76ef17d";
      final url =
          'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=vi';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        Map<String, dynamic> uniqueDays = {};
        for (var item in data['list']) {
          String date = item['dt_txt'].split(' ')[0];
          if (!uniqueDays.containsKey(date) ||
              item['dt_txt'].contains("12:00:00")) {
            uniqueDays[date] = item;
          }
        }

        setState(() {
          currentCity = name;
          var current = data['list'][0];
          temperature = "${current['main']['temp'].round()}°";
          description = current['weather'][0]['description'];
          humidity = "${current['main']['humidity']}%";
          windSpeed = "${current['wind']['speed']} m/s";

          dailyForecast = uniqueDays.values.toList();
          fullForecastRaw = data['list']; // Lưu 40 mốc thời gian
          isLoading = false;
        });

        _addToFavorites(name);
      }
    } catch (e) {
      setState(() {
        currentCity = "Lỗi kết nối";
        isLoading = false;
      });
    }
  }

  String _getWeekday(int day) {
    switch (day) {
      case 1:
        return "Thứ 2";
      case 2:
        return "Thứ 3";
      case 3:
        return "Thứ 4";
      case 4:
        return "Thứ 5";
      case 5:
        return "Thứ 6";
      case 6:
        return "Thứ 7";
      case 7:
        return "Chủ Nhật";
      default:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: Text(
          currentCity,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
              if (result != null && result is String)
                _fetchWeatherData(cityName: result);
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : RefreshIndicator(
              onRefresh: () => _fetchWeatherData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "${DateFormat('HH:mm').format(DateTime.now())}  ${_getWeekday(DateTime.now().weekday)}",
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 20),
                    _buildMainWeatherCard(),
                    const SizedBox(height: 30),
                    _sectionHeader("Dự báo những ngày tới"),
                    const SizedBox(height: 15),
                    _buildVerticalForecast(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1A1A1A),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 20),
            color: Colors.black,
            child: const Center(
              child: Text(
                "Weather App",
                style: TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const Divider(color: Colors.blueAccent, height: 1, thickness: 0.5),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              displayUsername ?? "dat",
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 20, bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Thành phố quan tâm",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: favorites.isEmpty
                ? const Center(
                    child: Text(
                      "Chưa có lịch sử",
                      style: TextStyle(color: Colors.white24),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final cityName = favorites[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: Colors.white54,
                          size: 20,
                        ),
                        title: Text(
                          cityName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Colors.white30,
                            size: 18,
                          ),
                          onPressed: () => _removeFromFavorites(cityName),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _fetchWeatherData(cityName: cityName);
                        },
                      );
                    },
                  ),
          ),
          const Divider(color: Colors.white10),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Đăng xuất",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMainWeatherCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blueAccent.shade400, Colors.blue.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                temperature,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 65,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description.toUpperCase(),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(Icons.water_drop, color: Colors.white60, size: 16),
                  const SizedBox(width: 5),
                  Text(humidity, style: const TextStyle(color: Colors.white)),
                  const SizedBox(width: 20),
                  const Icon(Icons.air, color: Colors.white60, size: 16),
                  const SizedBox(width: 5),
                  Text(windSpeed, style: const TextStyle(color: Colors.white)),
                ],
              ),
            ],
          ),
          const Icon(Icons.cloud, size: 70, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildVerticalForecast() {
    if (dailyForecast.isEmpty) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: dailyForecast.length,
        separatorBuilder: (context, index) =>
            const Divider(color: Colors.white10, height: 1),
        itemBuilder: (context, index) {
          var dayData = dailyForecast[index];
          String dateStr = dayData['dt_txt'].split(' ')[0];
          DateTime displayDate = DateTime.parse(dateStr);

          String weekday = index == 0
              ? "Hôm nay"
              : (index == 1 ? "Ngày mai" : _getWeekday(displayDate.weekday));
          String iconCode = dayData['weather'][0]['icon'];

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WeatherDetailScreen(
                    allForecastData: fullForecastRaw, // Truyền list 40 mốc
                    selectedDate: dateStr, // Truyền ngày yyyy-MM-dd
                    cityName: currentCity, // Truyền tên thành phố
                  ),
                ),
              );
            },
            child: ListTile(
              leading: SizedBox(
                width: 85,
                child: Text(
                  weekday,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              title: Row(
                children: [
                  Image.network(
                    "https://openweathermap.org/img/wn/$iconCode.png",
                    width: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dayData['weather'][0]['description'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              trailing: Text(
                "${dayData['main']['temp'].round()}°",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Icon(Icons.calendar_month, color: Colors.blueAccent, size: 20),
      ],
    );
  }
}
