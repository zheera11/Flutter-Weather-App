# 🌤️ Flutter Weather Application

A modern, cross-platform weather forecast application built using **Flutter** and **Dart**. Powered by the OpenWeatherMap API, it features real-time weather tracking, 5-day forecasting, dynamic Lottie animations, and local data caching for offline support.

---

## ✨ Key Features
* **Current Weather & Location:** Fetch real-time weather data based on the user's GPS location (`Geolocator`) or by searching any city globally.
* **5-Day Forecasting:** Detailed daily temperature trends and weather conditions presented in an interactive horizontal list.
* **Dynamic Backgrounds & Animations:** Smooth **Lottie animations** and adaptive gradient backgrounds that shift dynamically according to weather conditions (Clear, Rain, Snow, Thunderstorm, Clouds).
* **Local Caching (`SharedPreferences`):** Automatically caches the last searched city and weather data to ensure fast loading and offline accessibility.
* **State Management (`Provider`):** Clean and reactive state management architecture handling loading states, errors, and UI updates seamlessly.

---

## 📱 App Screenshots

| Home & Current Weather | City Search & GPS | Weather Details |
| :---: | :---: | :---: |
| ![Home](Screenshot_20261126-194956.jpg) | ![Search](Screenshot_20261126-195005.jpg) | ![Details](Screenshot_20261126-195405.jpg) |

---

## 🛠️ Tech Stack & Architecture
* **Framework:** Flutter
* **Programming Language:** Dart
* **State Management:** Provider
* **Networking & APIs:** HTTP package, OpenWeatherMap API, `flutter_dotenv` for secure API key management.
* **Location & Sensors:** Geolocator, Geocoding
* **UI & Assets:** Lottie Animations, Material Design

---

## 🚀 How to Run
1. Ensure you have the **Flutter SDK** installed on your system.
2. Clone this repository or download it as a ZIP.
3. Create a `.env` file in the root directory and add your OpenWeatherMap API key:
   ```env
   API_KEY=your_api_key_here
