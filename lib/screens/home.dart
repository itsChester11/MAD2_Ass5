import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:geocoding/geocoding.dart' as geocode;
import 'package:geolocator/geolocator.dart';
import 'package:mad2_ass5/screens/weather.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  Position? position;
  geocode.Location? locations;
  String _currentAddress = "";
  int _selectedIndex = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    checkPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hikers Watch'), backgroundColor: Colors.grey),
      body: Padding(
        padding: EdgeInsets.only(top: 60, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'MY LOCATION',
                style: TextStyle(color: Colors.blueAccent, fontSize: 30),
              ),
            ),
            Gap(15),
            Text(
              'Latitude: ${position?.latitude}',
              style: TextStyle(color: Colors.lightGreen, fontSize: 20),
            ),
            Gap(15),
            Text(
              'Longitude: ${position?.longitude}',
              style: TextStyle(color: Colors.redAccent, fontSize: 20),
            ),
            Gap(15),
            Text(
              'Accuracy: ${position?.accuracy}',
              style: TextStyle(color: Colors.orangeAccent, fontSize: 20),
            ),
            Gap(15),
            Text(
              'Altitude: ${position?.altitude}',
              style: TextStyle(color: Colors.lightBlueAccent, fontSize: 20),
            ),
            Gap(15),
            Text(
              'Address: ${_currentAddress.isNotEmpty ? _currentAddress : ''}',
              style: TextStyle(color: Colors.black, fontSize: 20),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          if (_selectedIndex == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => WeatherHome()),
            );
          }
        },
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.location_pin),
            label: 'Location',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.sunny), label: 'Weather'),
        ],
      ),
    );
  }

  Future<bool> checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location services are disabled. Please enable them.'),
        ),
      );
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are denied.')),
        );
        return false;
      }
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permissions are permanently denied.'),
          ),
        );
        return false;
      }
    }
    getLocation();
    return true;
  }

  void getLocation() async {
    if (!await checkPermission()) return;
    position = await Geolocator.getCurrentPosition();
    setState(() {});
    try {
      List<geocode.Placemark> placemarks = await geocode
          .placemarkFromCoordinates(position!.latitude, position!.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        setState(() {
          _currentAddress =
              '${place.name}, ${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}, ${place.country}';
        });
      }
    } catch (e) {
      print('Error getting address: $e');
      setState(() {
        _currentAddress = 'Failed to get address';
      });
    }
  }
}
