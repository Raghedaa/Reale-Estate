import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:real_estate/Theme/ThemeController.dart';

class BrandList extends StatefulWidget {
  final Function(int) onBrandSelected;

  const BrandList({Key? key, required this.onBrandSelected}) : super(key: key);

  @override
  _BrandListState createState() => _BrandListState();
}

class _BrandListState extends State<BrandList> {
  int _brandCategoryIndex = 0;
  var brandList = [
    {
      "name": "all",
      "icon": "",
    },
    {
      "name": "Ford",
      "icon": "assets/logos/ford.png",
    },
    {
      "name": "Mercedes",
      "icon": "assets/logos/mercedes.png",
    },
    {
      "name": "audi",
      "icon": "assets/logos/ic_audi_black.png",
    },
  ];

  void setBrandIndex(int currentIndex) {
    setState(() {
      _brandCategoryIndex = currentIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Text(
              "Brands".tr,
              style:TextStyle(
                fontSize: 20,
    fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            height: 100,
            width: double.infinity,
            child: ListView.builder(
              itemCount: brandList.length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return GestureDetector(
                    onTap: () {
                      setBrandIndex(index);
                      widget.onBrandSelected(index); // ← هذا هو السطر الذي ينفذ الفلترة عند اختيار "All"
                      print(brandList[index]["name"]!);
                    },
                    child: BrandItem(
                      imgAsset: brandList[index]["icon"]!,
                      index: 0,
                      isSelected: (_brandCategoryIndex == index),
                    ),
                  );
                }
                else {
                  return GestureDetector(
                    onTap: () {
                      setBrandIndex(index);
                      widget.onBrandSelected(index);
                    },

                    child: BrandItem(
                      imgAsset: brandList[index]["icon"]!,
                      index: index,
                      isSelected: (_brandCategoryIndex == index) ? true : false,
                    ),
                  );
                }
              },
            ),
          )
        ],
      ),
    );
  }
}

class BrandItem extends StatelessWidget {
  final String imgAsset;
  final int index;
  final bool isSelected;

  const BrandItem({
    Key? key,
    required this.imgAsset,
    required this.index,
    required this.isSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {


    ThemeController themeController=Get.find();
    return Container(
      margin: (index == 0)
          ? EdgeInsets.fromLTRB(20, 12, 10, 12)
          : EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      padding: (index == 0)
          ? EdgeInsets.symmetric(vertical: 20, horizontal: 25)
          : EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: (isSelected)
            ? Colors.black54
            : (index == 0)
            ? Colors.black12
            : Colors.white,
        boxShadow: [
          BoxShadow(
            color: themeController.isDarkMode.value
                ? Colors.blueGrey.shade800
                : Colors.white,
            blurRadius: 7,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: (index == 0)
          ? Center(
        child: Text(
          "All".tr,
          style:TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      )
          : Image.asset(
        imgAsset,
        width: 30,
        height: 30,
      ),
    );
  }
}