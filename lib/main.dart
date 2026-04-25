import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'models/weather_model.dart';
import 'services/weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  Future<WeatherData>? _weatherFuture;
  String _city = 'Cairo';

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  // 🔁 Now returns Future<void> so RefreshIndicator knows when to stop spinning
  Future<void> _fetchWeather() async {
    setState(() {
      _weatherFuture = _weatherService.getWeatherByCity(_city);
    });
    try {
      await _weatherFuture;
    } catch (_) {}
  }

  Future<void> _fetchCurrentLocationWeather() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Enable Location Services.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw Exception('Permission denied.');
      }
      if (permission == LocationPermission.deniedForever) throw Exception('Permission permanently denied.');

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _weatherFuture = _weatherService.getWeatherByCoordinates(
          position.latitude,
          position.longitude,
        );
      });
    } catch (e) {
      setState(() {
        _weatherFuture = Future.error(e);
      });
    }
  }

  LinearGradient _getWeatherGradient(String description) {
    final desc = description.toLowerCase();
    if (desc.contains('sunny') || desc.contains('clear')) {
      return const LinearGradient(colors: [Color(0xFFFF7E5F), Color(0xFFFEB47B)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else if (desc.contains('cloudy') || desc.contains('cloud') || desc.contains('overcast')) {
      return const LinearGradient(colors: [Color(0xFFB0BEC5), Color(0xFF78909C)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else if (desc.contains('partly')) {
      return const LinearGradient(colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else if (desc.contains('rain') || desc.contains('drizzle') || desc.contains('shower')) {
      return const LinearGradient(colors: [Color(0xFF4B6CB7), Color(0xFF182848)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else if (desc.contains('thunder') || desc.contains('storm')) {
      return const LinearGradient(colors: [Color(0xFF232526), Color(0xFF414345)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else if (desc.contains('snow') || desc.contains('sleet')) {
      return const LinearGradient(colors: [Color(0xFFE0EAFC), Color(0xFFCFDEF3)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    } else {
      return const LinearGradient(colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Weather App', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            tooltip: 'Use Current Location',
            onPressed: _fetchCurrentLocationWeather,
          ),
        ],
      ),
      body: FutureBuilder<WeatherData>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          // Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Colors.white), SizedBox(height: 16), Text('Fetching weather...', style: TextStyle(color: Colors.white, fontSize: 16))])),
            );
          }
          // Error State
          else if (snapshot.hasError) {
            return Container(
              decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF232526), Color(0xFF414345)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.cloud_off, size: 64, color: Colors.white), const SizedBox(height: 16), Padding(padding: const EdgeInsets.symmetric(horizontal: 24.0), child: Text(snapshot.error.toString(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16))), const SizedBox(height: 24), ElevatedButton.icon(onPressed: _fetchWeather, icon: const Icon(Icons.refresh), label: const Text('Retry'))])),
            );
          }
          // Success State
          else if (snapshot.hasData) {
            final weather = snapshot.data!;
            final gradient = _getWeatherGradient(weather.description);
            return Container(
              decoration: BoxDecoration(gradient: gradient),
              child: SafeArea(
                child: Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search city...',
                          hintStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(Icons.search, color: Colors.white),
                          suffixIcon: IconButton(icon: const Icon(Icons.clear, color: Colors.white), onPressed: () { setState(() { _city = 'Cairo'; }); _fetchWeather(); }),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.2),
                        ),
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) {
                            setState(() { _city = value; });
                            _fetchWeather();
                          }
                        },
                      ),
                    ),

                    // 🔁 Pull-to-Refresh Wrapper
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _fetchWeather,
                        color: Colors.white,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                weather.cityName,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Image.network(
                                weather.iconCode,
                                width: 120,
                                height: 120,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.cloud, size: 80, color: Colors.white),
                              ),
                              Text(
                                '${weather.temperature.toStringAsFixed(1)}°C',
                                style: const TextStyle(
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [Shadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
                                ),
                              ),
                              Text(
                                weather.description.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 32),

                              // 📊 Enhanced Details Card
                              Card(
                                elevation: 4,
                                color: Colors.white.withOpacity(0.15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      _buildInfoRow(Icons.thermostat, 'Feels Like', '${weather.feelsLike.toStringAsFixed(1)}°C'),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.water_drop, 'Humidity', '${weather.humidity}%'),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.air, 'Wind Speed', '${weather.windSpeed.toStringAsFixed(1)} km/h'),
                                      const Divider(color: Colors.white30),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildMiniInfo(Icons.wb_sunny, 'Sunrise', weather.sunrise),
                                          _buildMiniInfo(Icons.nightlight_round, 'Sunset', weather.sunset),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.sunny, 'UV Index', _getUVLabel(weather.uvIndex)),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.visibility, 'Visibility', '${weather.visibility.toStringAsFixed(1)} km'),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.compress, 'Pressure', '${weather.pressure.toInt()} mb'),
                                      const Divider(color: Colors.white30),
                                      _buildInfoRow(Icons.grain, 'Precipitation', '${weather.precipChance}% chance'),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0, bottom: 12.0),
                                  child: Text(
                                    '5-Day Forecast',
                                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 18, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 150,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: weather.forecastDays.length,
                                  itemBuilder: (context, index) {
                                    final day = weather.forecastDays[index];
                                    return _buildForecastCard(day);
                                  },
                                ),
                              ),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildForecastCard(ForecastDay day) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(day.dayName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Image.network(day.iconUrl, width: 40, height: 40),
          const SizedBox(height: 8),
          Text('${day.maxTemp.toInt()}°', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          Text('${day.minTemp.toInt()}°', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [Icon(icon, color: Colors.white), const SizedBox(width: 8), Text(label, style: const TextStyle(fontSize: 16, color: Colors.white))]),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildMiniInfo(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _getUVLabel(double uv) {
    if (uv <= 2) return '$uv (Low)';
    if (uv <= 5) return '$uv (Moderate)';
    if (uv <= 7) return '$uv (High)';
    if (uv <= 10) return '$uv (Very High)';
    return '$uv (Extreme)';
  }
}