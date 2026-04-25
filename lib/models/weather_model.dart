class WeatherData {
  final String cityName;
  final double temperature;
  final String description;
  final String iconCode;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final List<ForecastDay> forecastDays;

  // 🆕 New Professional Fields
  final String sunrise;
  final String sunset;
  final double uvIndex;
  final double visibility; // in km
  final double pressure; // in mb
  final int precipChance; // in %

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.forecastDays,
    required this.sunrise,
    required this.sunset,
    required this.uvIndex,
    required this.visibility,
    required this.pressure,
    required this.precipChance,
  });

  factory WeatherData.fromWeatherAPI(Map<String, dynamic> json) {
    final forecastJson = json['forecast']?['forecastday'] as List? ?? [];
    final forecastDays = forecastJson.map((day) => ForecastDay.fromJson(day)).toList();

    // 🆕 Safely extract today's astro & daily data
    final todayForecast = forecastJson.isNotEmpty ? forecastJson[0] : null;
    final astro = todayForecast?['astro'] ?? {};
    final todayDay = todayForecast?['day'] ?? {};

    return WeatherData(
      cityName: json['location']['name'],
      temperature: json['current']['temp_c'].toDouble(),
      description: json['current']['condition']['text'],
      iconCode: 'https:${json['current']['condition']['icon']}',
      feelsLike: json['current']['feelslike_c'].toDouble(),
      humidity: json['current']['humidity'],
      windSpeed: json['current']['wind_kph'].toDouble(),
      forecastDays: forecastDays,

      // 🆕 New values
      sunrise: astro['sunrise'] ?? '--:--',
      sunset: astro['sunset'] ?? '--:--',
      uvIndex: (json['current']['uv'] ?? 0).toDouble(),
      visibility: (json['current']['vis_km'] ?? 0).toDouble(),
      pressure: (json['current']['pressure_mb'] ?? 0).toDouble(),
      precipChance: (todayDay['daily_chance_of_rain'] ?? 0).toInt(),
    );
  }
}

class ForecastDay {
  final String dayName;
  final String condition;
  final String iconUrl;
  final double maxTemp;
  final double minTemp;

  ForecastDay({
    required this.dayName,
    required this.condition,
    required this.iconUrl,
    required this.maxTemp,
    required this.minTemp,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    final day = json['day'];
    final date = DateTime.parse(json['date']);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return ForecastDay(
      dayName: days[date.weekday - 1],
      condition: day['condition']['text'],
      iconUrl: 'https:${day['condition']['icon']}',
      maxTemp: day['maxtemp_c'].toDouble(),
      minTemp: day['mintemp_c'].toDouble(),
    );
  }
}