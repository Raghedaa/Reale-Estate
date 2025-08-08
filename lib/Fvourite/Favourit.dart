import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:real_estate/Fvourite/DataController.dart';
import 'package:real_estate/Lists/Car.dart';
import 'package:real_estate/Lists/Property.dart';
import 'package:real_estate/realestateScreen/Details_RealeEstate.dart';
import '../carScreen/DetailCars.dart';

class Favourite extends StatelessWidget {
  final DataController dataController = Get.find();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("favourite".tr),
          bottom: TabBar(
            tabs: [
              Tab(text: "Properties".tr),
              Tab(text: "Cars".tr),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPropertiesTab(),
            _buildCarsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertiesTab() {
    return Obx(() {
      if (dataController.favoriteProperties.isEmpty) {
        return Center(child: Text("No favorite properties yet".tr));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dataController.favoriteProperties.length,
        itemBuilder: (context, index) {
          final property = dataController.favoriteProperties[index];
          return _buildPropertyCard(property);
        },
      );
    });
  }

  Widget _buildCarsTab() {
    return Obx(() {
      if (dataController.favoriteCars.isEmpty) {
        return Center(child: Text("No favorite cars yet".tr));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dataController.favoriteCars.length,
        itemBuilder: (context, index) {
          final car = dataController.favoriteCars[index];
          return _buildCarCard(car);
        },
      );
    });
  }

  Widget _buildPropertyCard(Property property) {
    final propertyIndex = dataController.properties.indexOf(property);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Image.network(
          property.images.first,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
        title: Text(property.type!),
        subtitle: Text(property.price!),
        trailing: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () {
            dataController.togglePropertyFavorite(propertyIndex);
          },
        ),
        onTap: () => Get.to(() => Details(
          property: property,
          isFavorite: dataController.isPropertyFavorite(propertyIndex),
          onFavoriteToggle: () => dataController.togglePropertyFavorite(propertyIndex),
        )),
      ),
    );
  }

  Widget _buildCarCard(Car car) {
    final carIndex = dataController.cars.indexOf(car);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Image.network(
          car.images.first,
          width: 60,
          height: 60,
          fit: BoxFit.contain,
        ),
        title: Text("${car.brand} (${car.model})"),
        subtitle: Text("${car.price}"),
        trailing: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () {
            dataController.toggleCarFavorite(carIndex);
          },
        ),
        onTap: () => Get.to(() => DetailCars(
          car: car,
          isFavorite: true,
          onFavoriteToggle: () => dataController.toggleCarFavorite(carIndex),
        )),
      ),
    );
  }
}