import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  // create objects + variables + getters
  final _weatherService = WeatherService(dotenv.env['API_KEY'] ?? '');

  Weather? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  List<Weather> _forecast = [];

  Weather? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Weather> get forecast => _forecast;

  //create method for get dynamic background color

  List<Color> getBackgroundColor() {
    if (_weather == null) {
      return [const Color(0xFF1E2631), const Color(0xFF151B23)];
    }

    switch (_weather!.mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return [const Color(0xFF2C353E), const Color(0xFF1C2229)];

      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return [const Color(0xFF232B36), const Color(0xFF161C24)];

      case 'thunderstorm': // ⚡ ڕەنگی تایبەت بە هەورە بروسکە (تاریک و مۆری تۆخ)
        return [const Color(0xFF1F1A3A), const Color(0xFF120E22)];

      case 'snow': // ❄️ ڕەنگی تایبەت بە بەفر
        return [const Color(0xFF3B4D61), const Color(0xFF273444)];

      case 'clear':
        return [const Color(0xFF3B93AF), const Color(0xFF2B7A93)];

      default:
        return [const Color(0xFF1E2631), const Color(0xFF151B23)];
    }
  }

  // create method for save cache data
  Future<void> _saveCacheData(String cityName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_city', cityName);

    if (_weather != null) {
      await prefs.setString(
        'cached_weather',
        jsonEncode({
          'name': _weather!.cityName,
          'main': {
            'temp': _weather!.temperature,
            'humidity': _weather!.humidity,
          },
          'weather': [
            {'main': _weather!.mainCondition},
          ],
          'wind': {'speed': _weather!.windSpeed},
        }),
      );
    }
  }

  // create method for load cache data
  Future<void> _loadCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedWeatherString = prefs.getString('cached_weather');
    if (cachedWeatherString != null) {
      final Map<String, dynamic> jsonMap = jsonDecode(cachedWeatherString);
      _weather = Weather.fromJson(jsonMap);
    }
  }

  // create method for load last saved city
  Future<void> loadLastSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString('last_city');

    if (lastCity != null && lastCity.isNotEmpty) {
      await fetchWeatherByCityName(lastCity);
    } else {
      await fetchWeaherForCurrentCity();
    }
  }

  // create fetch weather for current city
  Future<void> fetchWeaherForCurrentCity() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String cityName = await _weatherService.getCurrentCity();
      _weather = await _weatherService.getWeather(cityName);
      _forecast = await _weatherService.get5DayForecast(cityName);
      await _saveCacheData(cityName);
    } catch (e) {
      _loadCachedData();
      _errorMessage =
          'Failed to get location weather. Please check your GPS or internet.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // create fetch weather by city name
  Future<void> fetchWeatherByCityName(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _weather = await _weatherService.getWeather(cityName);
      _forecast = await _weatherService.get5DayForecast(cityName);
      await _saveCacheData(cityName);
    } catch (e) {
      _loadCachedData();
      _errorMessage = 'City not found! Please enter a valid city name.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //get lottie animation
  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'assets/sunny.json';

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/cloudy.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/rainy.json';
      case 'thunderstorm':
        return 'assets/thunder.json';
      case 'snow':
        return 'assets/snowy.json';
      case 'clear':
        return 'assets/sunny.json';
      default:
        return 'assets/sunny.json';
    }
  }
}
