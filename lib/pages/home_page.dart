// ignore_for_file: strict_top_level_inference, avoid_print

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/providers/weather_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().loadLastSavedCity();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchCity() {
    final provider = context.read<WeatherProvider>();
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      provider.fetchWeatherByCityName(_searchController.text).then((_) {
        if (provider.errorMessage != null && mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
        }
      });
      _searchController.clear();
    }
  }

  void _getGeoLocationweather() {
    final provider = context.read<WeatherProvider>();
    provider.fetchWeaherForCurrentCity().then((_) {
      if (provider.errorMessage != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
      }
    });
  }

  String _getDayName(int index) {
    if (index == 0) return 'Tomorrow';
    DateTime futureDate = DateTime.now().add(Duration(days: index + 1));
    List<String> weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return weekDays[futureDate.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: weatherProvider.getBackgroundColor(),
              stops: const [0.0, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // search bar + location
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Enter city name...",
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.15),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onSubmitted: (_) => _searchCity(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _searchCity,
                        icon: const Icon(Icons.search, color: Colors.white),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _getGeoLocationweather,
                        icon: const Icon(
                          Icons.my_location,
                          color: Colors.amberAccent,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child:
                      weatherProvider.isLoading &&
                          weatherProvider.weather == null
                      ? Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : RefreshIndicator(
                          color: Colors.white,
                          backgroundColor: const Color(0xFF1E2631),
                          onRefresh: () async {
                            final currentCity =
                                weatherProvider.weather?.cityName;
                            if (currentCity != null && currentCity.isNotEmpty) {
                              await weatherProvider.fetchWeatherByCityName(
                                currentCity,
                              );
                            } else {
                              await weatherProvider.fetchWeaherForCurrentCity();
                            }
                          },
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                physics: AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom:60.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        // city name + animation + temperature
                                        Column(
                                          children: [
                                            Text(
                                              weatherProvider.weather?.cityName ??
                                                  'Loading city...',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    
                                            SizedBox(
                                              height: 180,
                                              child: LottieBuilder.asset(
                                                weatherProvider.getWeatherAnimation(
                                                  weatherProvider
                                                      .weather
                                                      ?.mainCondition,
                                                ),
                                              ),
                                            ),
                                    
                                            Text(
                                              '${weatherProvider.weather?.temperature.round() ?? '...'}°C',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 36,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        // humidity + wind speed
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.water_drop,
                                                  color: Colors.white70,
                                                  size: 28,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${weatherProvider.weather?.humidity ?? 0}%',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const Text(
                                                  'Humidity',
                                                  style: TextStyle(
                                                    color: Colors.white54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.air,
                                                  color: Colors.white70,
                                                  size: 28,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${weatherProvider.weather?.windSpeed ?? 0} m/s',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const Text(
                                                  'Wind',
                                                  style: TextStyle(
                                                    color: Colors.white54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 30),
                                        // 5 day forecast
                                        if (weatherProvider
                                            .forecast
                                            .isNotEmpty) ...[
                                          SizedBox(
                                            height: 145,
                                            child: ListView.builder(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 20,
                                              ),
                                              scrollDirection: Axis.horizontal,
                                              itemCount:
                                                  weatherProvider.forecast.length,
                                              itemBuilder: (context, index) {
                                                final dayForecast =
                                                    weatherProvider.forecast[index];
                                                return Container(
                                                  width: 110,
                                                  margin: const EdgeInsets.only(
                                                    right: 10,
                                                  ),
                                                  padding: const EdgeInsets.all(10),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white.withValues(
                                                      alpha: 0.15,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(16),
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        _getDayName(index),
                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      SizedBox(
                                                        height: 40,
                                                        width: 40,
                                                        child: LottieBuilder.asset(
                                                          weatherProvider
                                                              .getWeatherAnimation(
                                                                dayForecast
                                                                    .mainCondition,
                                                              ),
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        '${dayForecast.temperature.round()}°C',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
