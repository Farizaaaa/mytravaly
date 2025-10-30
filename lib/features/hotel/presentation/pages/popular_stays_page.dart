import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/core/utils/token_storage.dart';
import 'package:mytravaly/features/hotel/presentation/pages/search_page.dart';
import 'package:mytravaly/features/hotel/presentation/widgets/hotel_card.dart';

class PopularStaysPage extends StatefulWidget {
  const PopularStaysPage({super.key});

  @override
  State<PopularStaysPage> createState() => _PopularStaysPageState();
}

class _PopularStaysPageState extends State<PopularStaysPage> {
  List<dynamic> hotels = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPopularStays();
  }

  Future<void> fetchPopularStays() async {
    String token = await TokenStorage.getVisitorToken() ?? "";
    const url = 'https://api.mytravaly.com/public/v1/';

    final headers = {
      'authtoken': '71523fdd8d26f585315b4233e39d9263',
      'visitortoken': token,
      'Content-Type': 'application/json',
    };

    final data = {
      "action": "popularStay",
      "popularStay": {
        "limit": 10,
        "entityType": "Any",
        "filter": {
          "searchType": "byCity",
          "searchTypeInfo": {"country": "India", "state": "all", "city": "all"},
        },
        "currency": "INR",
      },
    };

    try {
      final response = await Dio().post(
        url,
        options: Options(headers: headers),
        data: data,
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        setState(() {
          hotels = response.data['data'];
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load hotels');
      }
    } catch (e) {
      log('Error fetching hotels: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 🔍 Search Bar (navigates to Search Page)
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SearchPage()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(
                left: 10,
                right: 10,
                top: 50,
                bottom: 10,
              ),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey),
                    SizedBox(width: 10),
                    Text(
                      "Search hotels, cities, or countries",
                      style: GoogleFonts.robotoMono(
                        textStyle: TextStyle(
                          fontSize: 12,
                          overflow: TextOverflow.ellipsis,

                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🏨 Hotel list section
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : hotels.isEmpty
                ? const Center(child: Text("No hotels found"))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: hotels.length,
                    itemBuilder: (context, index) {
                      final hotel = hotels[index];
                      final imageUrl = hotel['propertyImage'] ?? '';
                      final name = hotel['propertyName'] ?? 'Unknown';
                      final address = hotel['propertyAddress']?['street'] ?? '';
                      final price =
                          hotel['staticPrice']?['displayAmount'] ?? '';
                      final rating =
                          hotel['googleReview']?['data']?['overallRating']
                              ?.toString() ??
                          'N/A';

                      return HotelCard(
                        imageUrl: imageUrl,
                        name: name,
                        address: address,
                        price: price,
                        rating: rating,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
