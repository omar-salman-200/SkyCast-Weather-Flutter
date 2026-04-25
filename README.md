# SkyCast - Real-Time Weather App

SkyCast is a dynamic mobile application that provides live weather updates based on the user's precise location. This project allowed me to bridge the gap between hardware (GPS) and external web services (REST APIs).

### video Demo Link: 
https://drive.google.com/file/d/1sVPAX0dYLb31xzlOBCMly3ZQhuTGspui/view?usp=sharing

### Technical Core
* Geolocation: Integrated the `geolocator` package to fetch real-time device coordinates, requiring a deep understanding of mobile permission handling (Android/iOS).
* REST API Integration: Consumed the OpenWeatherMap API to retrieve meteorological data. I implemented custom JSON parsing to map API responses into clean Dart objects.
* Dynamic UI States: The app doesn't just show numbers; the background and icons reactively change based on the weather condition (e.g., toggling between sunny, rainy, and cloudy themes).
* Asynchronous Programming: Heavily utilized `Future` and `async/await` to ensure a smooth user experience while waiting for network responses.

### Tech Stack
* Framework: Flutter
* Language: Dart
* API: OpenWeatherMap REST API
* Packages: http, geolocator, intl


### How to Run
1.  Clone this repository.
2.  Run `flutter pub get` in the terminal.
3.  Ensure your device/emulator has Location Services enabled.
4.  Run `flutter run`.