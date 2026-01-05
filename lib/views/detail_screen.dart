import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherDetailScreen extends StatelessWidget {
  final List<dynamic> allForecastData;
  final String selectedDate; // Định dạng yyyy-MM-dd
  final String cityName;

  const WeatherDetailScreen({
    super.key,
    required this.allForecastData,
    required this.selectedDate,
    required this.cityName,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Lọc ra các khung giờ thuộc ngày được chọn
    final hourlyData = allForecastData.where((item) {
      return item['dt_txt'].toString().startsWith(selectedDate);
    }).toList();

    // 2. Logic tính nhiệt độ trung bình để đưa ra lời khuyên
    double avgTemp = 0;
    if (hourlyData.isNotEmpty) {
      double totalTemp = 0;
      for (var item in hourlyData) {
        totalTemp += item['main']['temp'];
      }
      avgTemp = totalTemp / hourlyData.length;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          cityName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.blueAccent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề ngày tháng
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              "Dự báo ngày ${DateFormat('dd/MM/yyyy').format(DateTime.parse(selectedDate))}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Danh sách các khung giờ
          Expanded(
            child: hourlyData.isEmpty
                ? const Center(
                    child: Text(
                      "Không có dữ liệu chi tiết",
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: hourlyData.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Colors.white12),
                    itemBuilder: (context, index) {
                      final item = hourlyData[index];
                      final time = item['dt_txt'].split(' ')[1].substring(0, 5);
                      final temp = item['main']['temp'].round();
                      final humidity = item['main']['humidity'];
                      final wind = item['wind']['speed'];
                      final description = item['weather'][0]['description'];
                      final icon = item['weather'][0]['icon'];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 50,
                              child: Text(
                                time,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              children: [
                                Image.network(
                                  "https://openweathermap.org/img/wn/$icon.png",
                                  width: 35,
                                ),
                                Text(
                                  "$humidity%",
                                  style: const TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Text(
                              "$temp°",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 25),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    description[0].toUpperCase() +
                                        description.substring(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    "Gió: $wind km/h",
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // --- PHẦN LỜI KHUYÊN THẬT LÒNG ---
          // Sử dụng lệnh if ngay trong danh sách children của Column
          if (avgTemp < 20)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A), // Màu nền tối nhẹ
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        "Lời khuyên thật lòng:",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Nên ở nhà nằm ngủ một giấc thật ngon, đừng đi cafe vừa lạnh vừa tốn tiền.",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
