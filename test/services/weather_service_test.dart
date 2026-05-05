import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/services/weather_service.dart';

void main() {
  group('WeatherApiService', () {
    test('WeatherData.fromJson should parse complete weather data correctly', () {
      final json = {
        'location': {'name': 'Philippines'},
        'current': {
          'last_updated': '2023-01-01T14:30:00Z',
          'temp_c': 28.5,
          'condition': {'text': 'Partly cloudy', 'code': 1003},
          'humidity': 75,
          'wind_kph': 15.2,
          'feelslike_c': 32.1,
        },
        'forecast': {
          'forecastday': [
            {
              'hour': List.generate(24, (i) => {
                'time': '2023-01-01T${i.toString().padLeft(2, '0')}:00:00Z',
                'temp_c': 25.0 + i * 0.5,
                'chance_of_rain': i > 12 ? 30 : 5,
                'condition': {'code': i > 12 ? 1063 : 1000},
                'is_day': i >= 6 && i <= 18 ? 1 : 0,
              })
            }
          ]
        }
      };

      final weatherData = WeatherData.fromJson(json);

      expect(weatherData.cityName, 'Philippines');
      expect(weatherData.dateTime, DateTime.parse('2023-01-01T14:30:00Z'));
      expect(weatherData.temperatureCelsius, 28.5);
      expect(weatherData.weatherConditionText, 'Partly cloudy');
      expect(weatherData.weatherConditionCode, '1003');
      expect(weatherData.chanceOfRain, 30.0); // From current hour (14 > 12)
      expect(weatherData.windSpeedKmh, 15.2);
      expect(weatherData.feelsLikeCelsius, 32.1);
      expect(weatherData.humidityPercent, 75);
      expect(weatherData.forecast, isNotEmpty);
    });

    test('WeatherData.fromJson should throw exception for invalid forecast data', () {
      final json = {
        'location': {'name': 'Test City'},
        'current': {
          'last_updated': '2023-01-01T12:00:00Z',
          'temp_c': 25.0,
          'condition': {'text': 'Sunny', 'code': 1000},
          'humidity': 60,
          'wind_kph': 10.0,
          'feelslike_c': 26.0,
        },
        'forecast': {
          'forecastday': [{
            'hour': []
          }]
        }
      };

      expect(() => WeatherData.fromJson(json), throwsA(isA<Exception>()));
    });

    test('getWeatherIconFromCode should return correct icons for different conditions', () {
      expect(getWeatherIconFromCode('1000', true), isNotNull); // Sunny day
      expect(getWeatherIconFromCode('1000', false), isNotNull); // Sunny night
      expect(getWeatherIconFromCode('1003', true), isNotNull); // Partly cloudy
      expect(getWeatherIconFromCode('1063', true), isNotNull); // Rain
      expect(getWeatherIconFromCode('1087', true), isNotNull); // Thunder
      expect(getWeatherIconFromCode('1066', true), isNotNull); // Snow
    });

    test('getWeatherIconFromCode should return default icon for unknown codes', () {
      expect(getWeatherIconFromCode('9999', true), isNotNull);
      expect(getWeatherIconFromCode('', true), isNotNull);
    });
  });

  group('ForecastItem', () {
    test('ForecastItem should store time, icon, and detail correctly', () {
      const timeOrTemp = '2 PM';
      const detail = '25°C';

      // Create a dummy IconData for testing
      final dummyIcon = const IconData(0xe000);

      final item = ForecastItem(
        timeOrTemp: timeOrTemp,
        icon: dummyIcon,
        detail: detail,
      );

      expect(item.timeOrTemp, timeOrTemp);
      expect(item.icon, dummyIcon);
      expect(item.detail, detail);
    });
  });
}