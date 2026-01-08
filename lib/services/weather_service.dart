import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = 'fbd8874ada5acfba7a18f03df14be1b8'; // Replace with your key

  Future<Weather> getCurrentWeather(String city) async {
    final url = Uri.parse('$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('City not found');
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<List<Forecast>> getForecast(String city) async {
    final url = Uri.parse('$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['list'];
      // Filter for next 3 days (take one per day, e.g., at 12:00)
      final Map<DateTime, Forecast> dailyForecasts = {};
      for (var item in list) {
        final forecast = Forecast.fromJson(item);
        final date = DateTime(forecast.date.year, forecast.date.month, forecast.date.day);
        if (!dailyForecasts.containsKey(date) && dailyForecasts.length < 3) {
          dailyForecasts[date] = forecast;
        }
      }
      return dailyForecasts.values.toList();
    } else {
      throw Exception('Failed to load forecast data');
    }
  }
}