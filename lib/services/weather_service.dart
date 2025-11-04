import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/weather.dart';

class WeatherService {
  static final String _apiKey =
      dotenv.env['API_KEY'] ?? 'fallback_key'; // Thay bằng API key thật
  static final String _baseUrl = dotenv.env['URL'] ?? 'fallback_url';

  // Lấy vị trí hiện tại
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // Lấy thời tiết theo tọa độ
  Future<Weather> getWeatherByLocation() async {
    final position = await getCurrentLocation();
    return getWeather(position.latitude, position.longitude);
  }

  // Lấy thời tiết theo lat, lon
  Future<Weather> getWeather(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    print('Requesting URL: $url'); // Debugging line
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
