// controllers/data_controller.dart
import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:real_estate/Lists/Car.dart';
import 'package:real_estate/Lists/Property.dart';
import'package:http/http.dart'as http;
import '../Token.dart';

class DataController extends GetxController {

  final RxList<Property> properties = <Property>[].obs;
  final filteredProperties = <Property>[].obs;
  final favoritePropertiesIndices = <int>{}.obs;

  final RxList<Car> cars = <Car>[].obs;
  final filteredCars = <Car>[].obs;
  final favoriteCarsIndices = <int>{}.obs;



  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading(true);
      await Future.wait([getProperties(), getVehicles()]);
    } finally {
      isLoading(false);
    }
  }


  Future<void> getProperties() async {
    try {
      isLoading(true);
      final token = await Token.getToken();
      if (token == null) {
        print('No token found');
        return;
      }

      var response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/renter/properties'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonList = jsonDecode(response.body) as List;
        properties.assignAll(jsonList.map((e) => Property.fromJson(e)).toList());
        filteredProperties.assignAll(properties);
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
    } finally {
      isLoading(false);
      update();
    }
  }
  Future<void> getVehicles() async {
    try {
      isLoading(true);
      final token = await Token.getToken();
      if (token == null) {
        print('No token found');
        return;
      }

      var response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/renter/vehicles'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token'
        },
      );

      if (response.statusCode == 200) {
        final jsonList = jsonDecode(response.body) as List<dynamic>;
        cars.assignAll(jsonList.map((json) => Car.fromJson(json)).toList());
        filteredCars.assignAll(cars);
      } else {
        print(response.reasonPhrase);
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final propertiesFavJson = prefs.getString('favorite_properties');
    if (propertiesFavJson != null) {
      favoritePropertiesIndices.assignAll(
          (json.decode(propertiesFavJson) as List<dynamic>).map((e) => e as int).toSet()
      );
    }

    final carsFavJson = prefs.getString('favorite_cars');
    if (carsFavJson != null) {
      favoriteCarsIndices.assignAll(
          (json.decode(carsFavJson) as List<dynamic>).map((e) => e as int).toSet()
      );
    }
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
        'favorite_properties',
        json.encode(favoritePropertiesIndices.toList())
    );

    await prefs.setString(
        'favorite_cars',
        json.encode(favoriteCarsIndices.toList())
    );
  }

  void togglePropertyFavorite(int index) {
    if (favoritePropertiesIndices.contains(index)) {
      favoritePropertiesIndices.remove(index);
    } else {
      favoritePropertiesIndices.add(index);
    }
    saveFavorites();
  }

  bool isPropertyFavorite(int index) {
    return favoritePropertiesIndices.contains(index);
  }

  List<Property> get favoriteProperties {
    return favoritePropertiesIndices.map((index) => properties[index]).toList();
  }

  void filterCarsByBrand(String brand) {
    filteredCars.assignAll(
        cars.where((car) => car.brand?.toLowerCase() == brand.toLowerCase()).toList()
    );
  }
  void toggleCarFavorite(int index) {
    if (favoriteCarsIndices.contains(index)) {
      favoriteCarsIndices.remove(index);
    } else {
      favoriteCarsIndices.add(index);
    }
    saveFavorites();
  }

  bool isCarFavorite(int index) {
    return favoriteCarsIndices.contains(index);
  }

  List<Car> get favoriteCars {
    return favoriteCarsIndices.map((index) => cars[index]).toList();
  }

  void filterProperties(String query) {
    if (query.isEmpty) {
      filteredProperties.assignAll(properties);
      return;
    }

    final queryLower = query.toLowerCase();

    filteredProperties.assignAll(
        properties.where((property) =>
        (property.title?.toLowerCase().contains(queryLower) ?? false) ||
            (property.type?.toLowerCase().contains(queryLower) ?? false) ||
            (property.city?.toLowerCase().contains(queryLower) ?? false) ||
            (property.address?.toLowerCase().contains(queryLower) ?? false)
        ).toList()
    );
  }

  void filterCars(String query) {
    filteredCars.assignAll(
        cars.where((car) =>
        (car.brand?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (car.model?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (car.city?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList()
    );
  }

  int _parsePrice(String? price) {
    if (price == null) return 0;
    return int.tryParse(price.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
  }
  void sortProperties({bool descending = true}) {
    filteredProperties.sort((a, b) {
      final priceA = _parsePrice(a.price);
      final priceB = _parsePrice(b.price);
      return descending ? priceB.compareTo(priceA) : priceA.compareTo(priceB);
    });
  }

  void sortCars({bool descending = true}) {
    filteredCars.sort((a, b) {
      final priceA = _parsePrice(a.price);
      final priceB = _parsePrice(b.price);
      return descending ? priceB.compareTo(priceA) : priceA.compareTo(priceB);
    });
    update();
  }

  void resetPropertiesFilter() {
    filteredProperties.assignAll(properties);
  }

  void resetCarsFilter() {
    filteredCars.assignAll(cars);
  }



  Car? getCarById(int id) {
    try {
      return cars.firstWhere((car) => car.id == id);
    } catch (e) {
      return null; // لو لم يجد السيارة
    }
  }

}