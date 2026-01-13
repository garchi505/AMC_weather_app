import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/weather.dart';
import 'package:flutter/foundation.dart'; 

class WeatherService {
  static const String apiKey = '5d804a855da4a73821cdf810fd9b1981';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  static Future<Weather> getWeather(String cityName) async {
    String fullUrl = '$baseUrl?q=$cityName&appid=$apiKey&units=metric';

    if (kIsWeb) {
      fullUrl = 'https://corsproxy.io/?' + Uri.encodeComponent(fullUrl);
    }

    try {
      final http.Response response = await http.get(Uri.parse(fullUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('City not found. Please check the spelling.');
      } else {
        throw Exception('Failed to load weather data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to the weather service.');
    }
  }
}
