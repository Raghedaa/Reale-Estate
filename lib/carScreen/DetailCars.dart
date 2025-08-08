import 'dart:convert';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:real_estate/Theme/ThemeController.dart';
import '../Fvourite/DataController.dart';
import '../Lists/Car.dart';
import '../Star_Rating.dart';
import '../Token.dart';
import 'package:intl/intl.dart';


class DetailCars extends StatefulWidget {
  final Car car;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  DetailCars({
    Key? key,
    required this.car,
    required this.isFavorite,
    required this.onFavoriteToggle,
  }) : super(key: key);
  @override
  _DetailCarsState createState() => _DetailCarsState();
}

class _DetailCarsState extends State<DetailCars> {
  late bool _isFavorite;
  int currentIndex = 0;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false; // Added loading state
  late double value=0.0;


  void updateRating( double rating) {
    setState(() {
      value = rating;
    });
  }
  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  void _next() {
    setState(() {
      currentIndex = (currentIndex + 1) % widget.car.images.length;
    });
  }

  void _prev() {
    setState(() {
      currentIndex = (currentIndex - 1) % widget.car.images.length;
    });
  }

postRating() async{
  final token = await Token.getToken();
  var headers = {
    'Accept': 'application/json',
    'Authorization': 'bearer $token',
    'Content-Type': 'application/json'
  };
  var request = http.Request('POST', Uri.parse('http://10.0.2.2:8000/api/renter/rate'));
  request.body = json.encode({
    "item_type": "vehicle",
    "item_id": widget.car.id,
    "rating": value.toString()
  });
  request.headers.addAll(headers);

  http.StreamedResponse response = await request.send();

  if (response.statusCode == 200) {
    print(await response.stream.bytesToString());
  }
  else {
  print(response.reasonPhrase);
  }

}
  Future<double> getRate() async {
    final token = await Token.getToken();
    var headers = {
      'Accept': 'application/json',
      'Authorization': 'bearer $token',
    };
    var request = http.Request('GET',
        Uri.parse('http://10.0.2.2:8000/api/renter/item-rate/vehicle/${widget.car.id}'));

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      final responseData = json.decode(await response.stream.bytesToString());
      return double.tryParse(responseData['rating'].toString()) ?? 0.0;
    } else {
      print(response.reasonPhrase);
      return 0.0;
    }
  }





  void _removeFromFavorites(Car caritem) {
    _toggleFavorite();
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onFavoriteToggle();
  }

  Future<void> Book_Car() async {
    final token = await Token.getToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login first'.tr)),
      );
      return;
    }

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select both start and end dates'.tr)),
      );
      return;
    }

    bool confirmBooking = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Booking'.tr),
        content: Text('Are you sure you want to book ${widget.car.brand} from ${_startDate!.day}/${_startDate!.month}/${_startDate!.year} to ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Confirm'.tr),
          ),
        ],
      ),
    );

    if (confirmBooking != true) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/renter/Booking'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "item_type": "vehicle",
          // "item_type": "vehicle" + "${widget.car.brand}",
          "item_id": widget.car.id,
          "from_date": _startDate!.toIso8601String().split('T')[0],
          "to_date": _endDate!.toIso8601String().split('T')[0],
        }),
      );

      final responseData = json.decode(response.body);
      print('Booking response: $responseData');

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking request submitted successfully! Waiting for owner confirmation.'.tr)),
        );

        await _showRatingDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete booking,The required period overlaps with another reservation.'.tr)),
        );
        final errorMessage = responseData['message'] ?? 'Failed to complete booking';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Booking error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error occurred: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showRatingDialog() async {
    double ratingValue = 0.0;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Column(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 40),
                  SizedBox(height: 10),
                  Text('Rate this car'.tr),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('How would you rate your experience?'.tr),
                  SizedBox(height: 20),
                  RatingBar.builder(
                    initialRating: ratingValue,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                    itemBuilder: (context, _) => Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),
                    onRatingUpdate: (rating) {
                      setState(() {
                        ratingValue = rating;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    updateRating(ratingValue);

                    await postRating();

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Thank you for your rating!'.tr)),
                    );
                  },
                  child: Text('Submit'.tr),
                ),
              ],
            );
          },
        );
      },
    );
  }













  List<Widget> _buildIndicator() {
    List<Widget> indicators = [];
    for (int i = 0; i < widget.car.images.length; i++) {
      indicators.add(
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == i
                ? Colors.white
                : Colors.white.withOpacity(0.5),
          ),
        ),
      );
    }
    return indicators;
  }

  ThemeController themeController=Get.find();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);


    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TopMenuAndShowcase(
                car: widget.car,
                currentIndex: currentIndex,
                onNext: _next,
                onPrev: _prev,
                indicators: _buildIndicator(),
              ),
              SizedBox(height: 20),
              Container(
                margin: EdgeInsets.fromLTRB(20, 15, 0, 10),
                padding: EdgeInsets.only(right: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Specifications".tr,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                    ),
                    IconButton(
                      onPressed: () => _removeFromFavorites(widget.car),
                      icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : Colors.grey,
                        size: 28,
                      ),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                height: 100,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 20),
                        padding: EdgeInsets.symmetric(horizontal: 50),
                        decoration: BoxDecoration(
                          color: themeController.isDarkMode.value
                              ? Colors.blueGrey[800]
                              : Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                "assets/icons/ic_speedometer.png",
                                height: 30,
                                width: 30,
                              ),
                              SizedBox(height: 10),
                              Text(
                                widget.car.year!,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 20),
                        padding: EdgeInsets.symmetric(horizontal: 50),
                        decoration: BoxDecoration(
                          color: themeController.isDarkMode.value
                              ? Colors.blueGrey[800]
                              : Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RotatedBox(
                                quarterTurns: 1,
                                child: Image.asset(
                                  "assets/icons/ic_cartopview.png",
                                  height: 30,
                                  width: 30,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Liftback'.tr,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(20, 15, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Description".tr,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.location_pin, color: Colors.deepOrangeAccent),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            widget.car.city!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: themeController.isDarkMode.value
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    Row(
                      children: [
                        Icon(Icons.attach_money_sharp,
                            color: Colors.deepOrangeAccent),
                        SizedBox(width: 5),
                        Text(
                          widget.car.price!,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          width: double.infinity,
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: MaterialButton(
                    onPressed: _isLoading ? null : Book_Car,
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        :  Text(
                            "Book Now".tr,
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),

              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () async {
                    final DateTimeRange? picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() {
                        _startDate = picked.start;
                        _endDate = picked.end;
                      });
                    }
                  },
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.grey.withOpacity(0.4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _startDate != null && _endDate != null
                                ? "${_startDate!.day}/${_startDate!.month}/${_startDate!.year} - ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}"
                                : "select Date".tr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

            ],
          ),
        ),
      ),
    );
  }
}
class TopMenuAndShowcase extends StatefulWidget {
  final Car car;
  final int currentIndex;
  final VoidCallback onNext;
  final VoidCallback onPrev;
  final List<Widget> indicators;
  final double initialValue;

  const TopMenuAndShowcase({
    Key? key,
    required this.car,
    required this.currentIndex,
    required this.onNext,
    required this.onPrev,
    required this.indicators,
    this.initialValue = 0.0,
  }) : super(key: key);

  @override
  _TopMenuAndShowcaseState createState() => _TopMenuAndShowcaseState();
}

class _TopMenuAndShowcaseState extends State<TopMenuAndShowcase> {
  late double value;

  ThemeController themeController=Get.find();
  double _carRating = 0.0;


  @override
  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
    _loadCarRating();

  }

  Future<void> _loadCarRating() async {
    bool _isLoading = false;
    try {
      setState(() => _isLoading = true);
      final rating = await getRate();
      print('Loaded rating: $rating'); // Debug print

      setState(() {
        _carRating = rating;
        value = rating;
      });
    } catch (e) {
      print('Error loading rating: $e');
      setState(() {
        _carRating = 0.0;
        value = 0.0;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }



  void updateRating(double rating) {
    setState(() {
      value = rating;
    });
  }

  Future<double> getRate() async {
    final token = await Token.getToken();
    var headers = {
      'Accept': 'application/json',
      'Authorization': 'bearer $token',
    };

    try {
      var request = http.Request(
        'GET',
        Uri.parse('http://10.0.2.2:8000/api/renter/item-rate/vehicle/${widget.car.id}'),
      );
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final responseData = json.decode(await response.stream.bytesToString());
        print('Rating response: $responseData');

        if (responseData['average_rating'] != null) {
          return double.tryParse(responseData['average_rating'].toString()) ?? 0.0;
        }
        else if (responseData['rating'] != null) {
          return double.tryParse(responseData['rating'].toString()) ?? 0.0;
        }
        return 0.0;
      } else {
        print('Rating API error: ${response.statusCode} - ${response.reasonPhrase}');
        return 0.0;
      }
    } catch (e) {
      print('Error in getRate: $e');
      return 0.0;
    }
  }




  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 350,
      decoration: BoxDecoration(
        color: Colors.white38,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.only(
          bottomRight: Radius.circular(50),
          bottomLeft: Radius.circular(50),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Stack(
          children: [
            Positioned(
              top: 70,
              right: 20,
              left: 20,
              bottom: 0,
              child: GestureDetector(
                onHorizontalDragEnd: (DragEndDetails details) {
                  if (details.velocity.pixelsPerSecond.dx > 0) {
                    widget.onPrev();
                  } else if (details.velocity.pixelsPerSecond.dx < 0) {
                    widget.onNext();
                  }
                },
                child: Image.network(
                  widget.car.images[widget.currentIndex],
                  width: 300,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              left: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    margin: EdgeInsets.fromLTRB(15, 0, 18, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 12),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.black,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 7,
                                spreadRadius: 0.5,
                              )
                            ],
                          ),
                          child: Image.network(
                            widget.car.images.first,
                            width: 25,
                            height: 25,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${widget.car.brand}",
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                "${widget.car.model}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FadeInUp(
                              child: Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.orange),
                                  const SizedBox(width: 4),
                                  Text(
                                    _carRating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ],
                    ),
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
