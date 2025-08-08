
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:real_estate/Drawer.dart';
import 'package:real_estate/Lists/Car.dart';
import 'package:real_estate/Lists/Property.dart';
import 'package:real_estate/carScreen/DetailCars.dart';
import 'package:real_estate/carScreen/carsPage.dart';
import 'package:real_estate/realestateScreen/Details_RealeEstate.dart';
import 'package:real_estate/realestateScreen/RealEstate_Page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Fvourite/DataController.dart';
import 'Theme/ThemeController.dart';
import 'Token.dart';
import 'package:http/http.dart'as http;

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ThemeController themeController = Get.find();
  // final DataController dataController = Get.find();
  final DataController dataController = Get.put(DataController());
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  final List<Map<String, dynamic>> _categoryIcons = [
    {"icon": Icons.directions_car, "title": "Cars".tr, "page": Cars_Page()},
    {"icon": Icons.apartment, "title": "Apartments".tr, "page": RealEstate_Page()},
    {"icon": Icons.store, "title": "Shops".tr, "page": null},
    {"icon": Icons.villa, "title": "Villas".tr, "page": null},
  ];

  final List<Map<String, dynamic>> _advertisements = [
    {
      "title": "سيارة فاخرة",
      "description": "سيارة 2023 بحالة ممتازة",
      "image": "assets/images/tesla_1.png",
      "type": "car"
    },
    {
      "title": "شقة رائعة",
      "description": "شقة 3 غرف في موقع ممتاز",
      "image": "assets/images/welcome.jpg",
      "type": "property"
    },
    {
      "title": "محل تجاري",
      "description": "محل في منطقة تجارية مزدحمة",
      "image": "assets/images/welcome.jpg",
      "type": "property"
    },
    {
      "title": "فيلا فاخرة",
      "description": "فيلا مع مسبح وحديقة",
      "image": "assets/images/loginBackground.jpg",
      "type": "property"
    },
  ];




  @override
  void initState() {
    super.initState();
    dataController.loadData();
    _searchController.addListener(_onSearchChanged);
    _pageController = PageController(initialPage: 0);
    _startAutoScroll();
    _loadUserData();
  }

////////////////////
  String email = "";
  String name = "";
  String photo = "";

  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      email = prefs.getString("email") ?? "";
      name = prefs.getString("name") ?? "";
      photo = prefs.getString("photo") ?? "";
    });
  }
  /////////////////////


  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(Duration(seconds: 3), (Timer timer) {
      if (_currentPage < _advertisements.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeIn,
      );
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    // dataController.filterProperties(query);
    // dataController.filterCars(query);
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    dataController.resetPropertiesFilter();
    dataController.resetCarsFilter();
  }

  void _handleAdvertisementTap(int index) {
    final ad = _advertisements[index];
    try {
      if (ad["type"] == "car" && dataController.cars.isNotEmpty) {
        Get.to(() => Cars_Page());
      } else if (ad["type"] == "property" && dataController.properties.isNotEmpty) {
        Get.to(() => RealEstate_Page());
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not navigate: ${e.toString()}');
    }
  }

  Widget _buildCategoryIcons() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      child: SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _categoryIcons.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: InkWell(
                onTap: () {
                  if (_categoryIcons[index]["page"] != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => _categoryIcons[index]["page"]),
                    );
                  }
                },
                child: Column(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: themeController.isDarkMode.value
                            ? Colors.blueGrey[800]
                            : Colors.white70,
                        border: Border.all(color: Colors.black, width: 1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _categoryIcons[index]["icon"],
                        size: 30,
                        color: themeController.isDarkMode.value
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      _categoryIcons[index]["title"],
                      style: TextStyle(
                        fontSize: 12,
                        color: themeController.isDarkMode.value
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAdvertisements() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Text(
              "Advertisements".tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: themeController.isDarkMode.value
                    ? Colors.white
                    : Colors.black,
              ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 170,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  itemCount: _advertisements.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: GestureDetector(
                        onTap: () => _handleAdvertisementTap(index),
                        child: Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Container(
                            color: themeController.isDarkMode.value
                                ? Colors.blueGrey[800]
                                : Colors.white70,
                            width: MediaQuery.of(context).size.width * 0.85,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Image.asset(
                                    _advertisements[index]["image"],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Icon(Icons.error),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _advertisements[index]["title"],
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        _advertisements[index]["description"],
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(
                      _advertisements.length,
                          (index) => Container(
                        width: 8.0,
                        height: 8.0,
                        margin: EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPage == index
                              ? Colors.blue
                              : Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarsSection() {

    return Obx(() {
      if (dataController.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Text(
              "Cars".tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: themeController.isDarkMode.value
                    ? Colors.white
                    : Colors.black,            ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: Obx(() {
              if (dataController.cars.isEmpty) {
                return Center(child: Text("No cars available".tr));
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: dataController.cars.length,
                itemBuilder: (context, index) {
                  final car = dataController.cars[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => DetailCars(
                          car: car,
                          isFavorite: dataController.isCarFavorite(index),
                          onFavoriteToggle: () => dataController.toggleCarFavorite(index),
                        ));
                      },
                      child: Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Container(
                          color: themeController.isDarkMode.value
                              ? Colors.blueGrey[800]
                              : Colors.white70,
                          width: 150,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: car.images != null
                                    ? Image.network(
                                  car.images.first,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(Icons.car_repair),
                                )
                                    : Icon(Icons.car_repair),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      car.brand ?? 'No type',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      car.model ?? 'No model',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  });
        }
  Widget _buildPropertiesSection() {

    return Obx(() {
      if (dataController.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      return Padding(
      padding: const EdgeInsets.only(left: 16, top: 20, bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Text(
              "Properties".tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: themeController.isDarkMode.value
                    ? Colors.white
                    : Colors.black,            ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: Obx(() {
              if (dataController.properties.isEmpty) {
                return Center(child: Text("No properties available".tr));
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: dataController.properties.length,
                itemBuilder: (context, index) {
                  final property = dataController.properties[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => Details(
                          property: property,
                          isFavorite: dataController.isPropertyFavorite(index),
                          onFavoriteToggle: () => dataController.togglePropertyFavorite(index),
                        ));
                      },
                      child: Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Container(
                          color: themeController.isDarkMode.value
                              ? Colors.blueGrey[800]
                              : Colors.white70,
                          width: 150,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: property.images != null
                                    ? Image.network(
                                  property.images.first,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(Icons.home),
                                )
                                    : Icon(Icons.home),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      property.type ?? 'No type',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      property.city ?? 'No location',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  });}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MyDrawer(),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
            children: [
        // Search Bar
        Padding(
        padding: const EdgeInsets.all(10.0),
        child: TextField(

          controller: _searchController,
          focusNode: _searchFocusNode,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear),
              onPressed: _clearSearch,
            )
                : null,
            hintText: 'Search...'.tr,
            hintStyle: TextStyle(color: themeController.isDarkMode.value
                ? Colors.white
                : Colors.black,),
            filled: true,
            fillColor:  themeController.isDarkMode.value
                ? Colors.grey[800]
                : Colors.grey[200],
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black54),
              borderRadius: BorderRadius.all(Radius.circular(35.0)),
            ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange),
                borderRadius: BorderRadius.all(Radius.circular(35.0)),
              ),
            ),
          ),
      ),
          // Categories
          _buildCategoryIcons(),

          // Advertisements
          _buildAdvertisements(),

          // Cars Section
          _buildCarsSection(),

          // Properties Section
          _buildPropertiesSection(),
        ],
        ),
      ),
    );
  }
}