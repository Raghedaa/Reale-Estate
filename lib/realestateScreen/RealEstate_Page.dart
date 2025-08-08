import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:real_estate/Theme/ThemeController.dart';
import 'package:real_estate/Lists/Property.dart';
import '../Fvourite/DataController.dart';
import '../Fvourite/Favourit.dart';
import 'Details_RealeEstate.dart';

class RealEstate_Page extends StatefulWidget {
  @override
  _RealEstate_PageState createState() => _RealEstate_PageState();
}

class _RealEstate_PageState extends State<RealEstate_Page> {
  final DataController dataController = Get.find();
  final ThemeController themeController = Get.find();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    await dataController.getProperties();
    setState(() => _isLoading = false);
  }

  Future<void> _onRefresh() async {
    await dataController.getProperties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: themeController.isDarkMode.value
      //     ? themeController.darkTheme.primaryColor
      //     : themeController.lightTheme.primaryColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 23),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSortRow(),
                    Expanded(child: _buildPropertiesList()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text:  TextSpan(
              style: TextStyle(fontSize: 24, color: Colors.black87),
              children: [
                TextSpan(
                  text: "Discover Your\nDream Home".tr,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20,color:themeController.isDarkMode.value
                      ? Colors.white
                      : Colors.black,),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () => Get.to(() => Favourite()),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _showSearchDialog(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Search Properties'.tr),
        content: TextField(
          decoration: InputDecoration(hintText: 'Enter search term'.tr),
          onChanged: (value) => dataController.filterProperties(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () {
              dataController.resetPropertiesFilter();
              Get.back();
            },
            child: Text('Reset'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSortRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
         Text(
          "Available Properties".tr,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
        IconButton(
          onPressed: _showSortOptions,
          icon: const Icon(Icons.sort),
        ),
      ],
    );
  }

  void _showSortOptions() {
    Get.bottomSheet(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.price_change),
            title:  Text("Highest Price".tr,style: TextStyle(color: themeController.isDarkMode.value
            ? Colors.white
                : Colors.black,),),
            onTap: () {
              dataController.sortProperties(descending: true);
              Get.back();
            },
          ),
          ListTile(
            leading: const Icon(Icons.price_change_outlined),
            title:  Text("Lowest Price".tr,style: TextStyle(color: themeController.isDarkMode.value
                ? Colors.white
                : Colors.black,)),
            onTap: () {
              dataController.sortProperties(descending: false);
              Get.back();
            },
          ),
          ListTile(
            leading: const Icon(Icons.clear),
            title:  Text("Clear Filter".tr,style: TextStyle(color: themeController.isDarkMode.value
                ? Colors.white
                : Colors.black,)),
            onTap: () {
              dataController.resetPropertiesFilter();
              Get.back();
            },
          ),
        ],
      ),
      backgroundColor: themeController.isDarkMode.value
          ? Colors.grey[800]
          : Colors.white,    );
  }

  Widget _buildPropertiesList() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return Obx(() {
      if (dataController.filteredProperties.isEmpty) {
        return Center(child: Text('No properties found'.tr));
      }

      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView.builder(
          itemCount: dataController.filteredProperties.length,
          itemBuilder: (context, index) {
            final property = dataController.filteredProperties[index];
            return _buildPropertyCard(property, index);
          },
        ),
      );
    });
  }

  Widget _buildPropertyCard(Property property, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: PropertyCard(
        property: property,
        index: index,
        onTap: () => Get.to(() => Details(
          property: property,
          isFavorite: dataController.favoritePropertiesIndices.contains(index),
          onFavoriteToggle: () => dataController.togglePropertyFavorite(index),
        )),
      ),
    );
  }}

class PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  final int index;

  const PropertyCard({
    Key? key,
    required this.property,
    required this.onTap,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dataController = Get.find<DataController>();
    final ThemeController themeController = Get.find();

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: themeController.isDarkMode.value
              ? Colors.blueGrey[800]
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    property.images.first,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xff48e256),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(property.status!),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      property.price!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                            property.title!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 17,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1),
                      ),
                      Obx(() {
                        final isFavorite = dataController.favoritePropertiesIndices.contains(index);
                        return GestureDetector(
                          onTap: () => dataController.togglePropertyFavorite(index),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.grey,
                            size: 28,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_pin, size: 17),
                      const SizedBox(width: 4),
                      Text(
                        property.city! + "  /  " + property.address!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}