import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:real_estate/Lists/Property.dart';
import 'package:real_estate/Lists/Car.dart';

class FavoritesRepository {
  static const String _propertyKey = 'favorite_properties';
  static const String _carKey = 'favorite_cars';

  Future<Set<int>> _getFavoriteIndices(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getString(key);
    if (favoritesJson != null) {
      return (json.decode(favoritesJson) as List<dynamic>)
          .map((e) => e as int)
          .toSet();
    }
    return Set();
  }

  Future<List<Property>> getFavoriteProperties(List<Property> allProperties) async {
    final indices = await _getFavoriteIndices(_propertyKey);
    return indices.map((index) => allProperties[index]).toList();
  }

  Future<List<Car>> getFavoriteCars(List<Car> allCars) async {
    final indices = await _getFavoriteIndices(_carKey);
    return indices.map((index) => allCars[index]).toList();
  }
  Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_propertyKey);
    await prefs.remove(_carKey);
  }

}