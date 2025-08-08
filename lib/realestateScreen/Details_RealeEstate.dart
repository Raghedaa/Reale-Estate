import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import '../Star_Rating.dart';
import '../Lists/Property.dart';
import '../Token.dart';
import 'package:http/http.dart' as http;

class Details extends StatefulWidget {
  final Property property;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const Details({
    Key? key,
    required this.property,
    required this.isFavorite,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late bool _isFavorite;
  late double value = 0.0;
  TextEditingController dateController =
  TextEditingController(text: "June 23 - 27");
  int currentIndex = 0;
  final double _dragSensitivity = 15.0;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  double _propertyRating = 0.0;


  void _next() {
    if (widget.property.images.length <= 1) return;
    setState(() {
      currentIndex = (currentIndex + 1) % widget.property.images.length;
    });
  }

  void _prev() {
    if (widget.property.images.length <= 1) return;
    setState(() {
      currentIndex = (currentIndex - 1) % widget.property.images.length;
    });
  }

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _loadPropertyRating();
  }
  Future<void> _loadPropertyRating() async {
    try {
      setState(() => _isLoading = true);
      final rating = await getRate();
      print('Loaded rating: $rating'); // Debug print

      setState(() {
        _propertyRating = rating;
        value = rating;
      });
    } catch (e) {
      print('Error loading rating: $e');
      setState(() {
        _propertyRating = 0.0;
        value = 0.0;
      });
    } finally {
      setState(() => _isLoading = false);
    }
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
      "item_type": "property",
      "item_id": widget.property.id,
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

    try {
      var request = http.Request(
        'GET',
        Uri.parse('http://10.0.2.2:8000/api/renter/item-rate/property/${widget.property.id}'),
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
  Future<void> book_property() async {
    // 1. First check for token
    final token = await Token.getToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please login first'.tr)),
      );
      return;
    }

    // 2. Validate date selection
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select both start and end dates'.tr)),
      );
      return;
    }

    // 3. Show booking confirmation dialog
    bool confirmBooking = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Booking'.tr),
        content: Text(
          // 'Are you sure you want to book ${widget.property.title} from ${_startDate!.day}/${_startDate!.month}/${_startDate!.year} to ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}?'
            'booking_confirmation_message'.trParams({
              'property': widget.property.title ?? '',
              'startDay': _startDate!.day.toString(),
              'startMonth': _startDate!.month.toString(),
              'startYear': _startDate!.year.toString(),
              'endDay': _endDate!.day.toString(),
              'endMonth': _endDate!.month.toString(),
              'endYear': _endDate!.year.toString(),
            })


        ),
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
      // 4. Make booking request
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/renter/Booking'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "item_type": "property", // Changed from "vehicle" to "property"
          "item_id": widget.property.id,
          "from_date": _startDate!.toIso8601String().split('T')[0],
          "to_date": _endDate!.toIso8601String().split('T')[0],
        }),
      );

      // 5. Handle response
      final responseData = json.decode(response.body);
      print('Booking response: $responseData');

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Booking request submitted successfully! Waiting for owner confirmation.'.tr)),
        );

        // 6. Show rating dialog after successful booking
        await _showRatingDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete booking,The required period overlaps with another reservation.'.tr)),
        );
        // final errorMessage = responseData['message'] ?? 'Failed to complete booking';
        // throw Exception(errorMessage);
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
                  Text('Rate this property'.tr),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('How would you rate this property?'.tr),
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

  void updateRating(double rating) {
    setState(() {
      value = rating;
    });
  }



  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onFavoriteToggle();
  }















  List<Widget> _buildIndicator() {
    if (widget.property.images.length <= 1) return [];

    return List.generate(
      widget.property.images.length,
          (index) => GestureDetector(
        onTap: () => setState(() => currentIndex = index),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          width: currentIndex == index ? 12 : 8,
          height: currentIndex == index ? 12 : 8,
          margin: EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == index
                ? Colors.white
                : Colors.white.withOpacity(0.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      if (details.delta.dx > _dragSensitivity) {
                        _prev();
                      } else if (details.delta.dx < -_dragSensitivity) {
                        _next();
                      }
                    },
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: 300),
                      child: Image.network(
                        key: ValueKey<String>(
                            widget.property.images[currentIndex]),
                        widget.property.images[currentIndex],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.error, color: Colors.white),
                      ),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(0.3, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        );
                      },
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                  if (widget.property.images.length > 1)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _buildIndicator(),
                      ),
                    ),
                ],
              ),
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new,color: Colors.black,),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(10),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FadeInUp(
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text(
                            _propertyRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 16.0,
                bottom: 100.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.property.type!,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : Colors.grey,
                          size: 28,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(10),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 20,
                        color: Colors.deepOrangeAccent,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${widget.property.city!}  /  ${widget.property.address!}",
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.attach_money_sharp,
                          color: Colors.deepOrangeAccent),
                      SizedBox(width: 5),
                      Text(
                        widget.property.price!,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.property.title!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.property.description!,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: SizedBox(
          width: MediaQuery.of(context).size.width *
              0.90,
          height: 70,
          child: FloatingActionButton.extended(
            onPressed: () {},
            backgroundColor: Colors.black.withAlpha(200),
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            label:Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_month_outlined),
                          const SizedBox(width: 10),
                          Text(
                            _startDate != null && _endDate != null
                                ? "${_startDate!.day}/${_startDate!.month}/${_startDate!.year} - ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}"
                                : "select Date".tr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),



                  SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    child: MaterialButton(
                      onPressed: _isLoading ? null : book_property,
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

                ]
            ),
          ),
        ),
      ),




      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}


