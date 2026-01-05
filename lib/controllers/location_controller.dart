import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationController {
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Dịch vụ định vị bị tắt.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied)
        return Future.error('Quyền truy cập bị từ chối.');
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<String> getCityName(double lat, double lon) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
    return placemarks[0].locality ?? "Vị trí lạ";
  }
}
