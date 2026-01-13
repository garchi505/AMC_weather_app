// lib/main.dart
import 'package:flutter/material.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Weather App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const WeatherSearchScreen(),
    );
  }
}

class WeatherSearchScreen extends StatefulWidget {
  const WeatherSearchScreen({super.key});

  @override
  State<WeatherSearchScreen> createState() => _WeatherSearchScreenState();
}

class _WeatherSearchScreenState extends State<WeatherSearchScreen> {
  final TextEditingController _cityController = TextEditingController();
  Future<Weather>? _weatherFuture;

  // Function to call the weather service
  void _fetchWeather(String cityName) {
    setState(() {
      _weatherFuture = WeatherService.getWeather(cityName);
    });
  }

  @override
  void initState() {
    super.initState();
    // Fetch weather for Manila by default when the app starts
    _fetchWeather('Manila');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- SEARCH BAR ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      labelText: 'Enter City Name',
                      hintText: 'e.g., Manila, London',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // Allows submitting with the keyboard's "done" button
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        _fetchWeather(value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    if (_cityController.text.isNotEmpty) {
                      _fetchWeather(_cityController.text);
                    }
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // --- WEATHER DISPLAY AREA ---
            Expanded(
              child: Center(
                child: FutureBuilder<Weather>(
                  future: _weatherFuture,
                  builder: (context, snapshot) {
                    // 1. If we are still waiting for data, show a loading spinner
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }
                    // 2. If an error occurred, display the error message
                    if (snapshot.hasError) {
                      return Text(
                        snapshot.error.toString().replaceFirst('Exception: ', ''),
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      );
                    }
                    // 3. If we have data, display it
                    if (snapshot.hasData) {
                      final weather = snapshot.data!;
                      return _buildWeatherDisplay(weather);
                    }
                    // 4. Default case (should not happen if initState calls _fetchWeather)
                    return const Text('Enter a city to get the weather');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget to display the weather information
  Widget _buildWeatherDisplay(Weather weather) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          weather.city,
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          '${weather.temperature.toStringAsFixed(1)}°C',
          style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w200),
        ),
        const SizedBox(height: 10),
        Text(
          weather.description,
          style: const TextStyle(fontSize: 24, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildWeatherDetail('Humidity', '${weather.humidity}%'),
            _buildWeatherDetail('Wind Speed', '${weather.windSpeed} m/s'),
          ],
        ),
      ],
    );
  }

  // Helper widget for detail rows
  Widget _buildWeatherDetail(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}
