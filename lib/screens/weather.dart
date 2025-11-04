import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geocode;
import 'package:mad2_ass5/weather_api.dart';
import 'package:weather/weather.dart';

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final WeatherFactory _weatherFactory = WeatherFactory(OPENWEATHER_API_KEY);
  Weather? _weather;
  String _currentAddress = "";

  @override
  void initState() {
    super.initState();
    _fetchLocationAndWeather();
  }

  Future<void> _fetchLocationAndWeather() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      Weather weather = await _weatherFactory.currentWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      List<geocode.Placemark> placemarks = await geocode
          .placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        _currentAddress =
            '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }

      setState(() {
        _weather = weather;
      });
    } catch (e) {
      print('Error fetching location or weather: $e');
      setState(() {
        _currentAddress = 'Unable to retrieve address';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Weather Data',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        shadowColor: const Color.fromARGB(255, 56, 15, 151),
      ),
      body: Center(
        child: _weather != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 55),
                  Text(
                    'Address:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 19,
                    ),
                  ),
                  Text(
                    _currentAddress,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${_weather!.temperature!.celsius?.toStringAsFixed(2)}°C',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 42.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _weather!.weatherDescription ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w300,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildWeatherInfoRow(
                    icon: Icons.water_drop,
                    label: 'Humidity: ${_weather!.humidity}%',
                    color: Colors.blue,
                  ),
                  _buildWeatherInfoRow(
                    icon: Icons.air,
                    label: 'Wind Speed: ${_weather!.windSpeed} m/s',
                    color: Colors.green,
                  ),
                ],
              )
            : const CircularProgressIndicator(color: Colors.blue),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildWeatherInfoRow({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12.5),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 18.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      selectedItemColor: const Color.fromARGB(255, 155, 99, 43),
      unselectedItemColor: Colors.grey,
      currentIndex: 1,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.location_pin),
          label: 'Location',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.sunny), label: 'Weather'),
      ],
      onTap: (index) {
        if (index == 0) {
          Navigator.pop(context);
        }
      },
    );
  }
}
