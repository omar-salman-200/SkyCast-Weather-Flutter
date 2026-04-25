import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String apiKey = '4e5868d3a7574cac807104402261604';
  // ✅ Changed to forecast endpoint
  static const String baseUrl = 'http://api.weatherapi.com/v1/forecast.json';

  Future<WeatherData> getWeatherByCity(String city) async {
    try {
      // ✅ Added &days=5 to fetch 5-day forecast
      final uri = Uri.parse('$baseUrl?key=$apiKey&q=$city&days=5');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return WeatherData.fromWeatherAPI(json);
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else if (response.statusCode == 400) {
        throw Exception('City not found');
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<WeatherData> getWeatherByCoordinates(double lat, double lon) async {
    try {
      final uri = Uri.parse('$baseUrl?key=$apiKey&q=$lat,$lon&days=5');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return WeatherData.fromWeatherAPI(json);
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Location error: $e');
    }
  }
}