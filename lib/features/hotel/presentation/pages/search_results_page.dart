import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/core/utils/token_storage.dart';
import 'package:mytravaly/features/hotel/presentation/widgets/hotel_card.dart';

class SearchResultsPage extends StatefulWidget {
  final String searchType;
  final List<String> searchQuery;
  final String searchText;

  const SearchResultsPage({
    super.key,
    required this.searchType,
    required this.searchQuery,
    required this.searchText,
  });

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final Dio _dio = Dio();
  List<dynamic> hotels = [];
  bool isLoading = false;
  bool hasMore = true;
  int offset = 0;
  final int limit = 5;

  @override
  void initState() {
    super.initState();
    _fetchHotels();
  }

  Future<void> _fetchHotels() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    // ✅ Correct endpoint
    const String baseUrl = "https://api.mytravaly.com/public/v1/";

    // ✅ Correct JSON structure (API requires nested "searchCriteria")
    final data = {
      "action": "getSearchResultListOfHotels",
      "getSearchResultListOfHotels": {
        "searchCriteria": {
          "checkIn": "2026-07-11",
          "checkOut": "2026-07-12",
          "rooms": 2,
          "adults": 2,
          "children": 0,
          "searchType": widget.searchType,
          "searchQuery": widget.searchQuery,
          "accommodation": [
            "all",
            "hotel", //allowed "hotel","resort","Boat House","bedAndBreakfast","guestHouse","Holidayhome","cottage","apartment","Home Stay", "hostel","Guest House","Camp_sites/tent","co_living","Villa","Motel","Capsule Hotel","Dome Hotel","all"
          ],
          "arrayOfExcludedSearchType": [
            "street", //allowed street, city, state, country
          ],
          "highPrice": "3000000",
          "lowPrice": "0",
          "limit": 5,
          "preloaderList": [],
          "currency": "INR",
          "rid": 0,
        },
      },
    };

    try {
      log("➡️ Sending Request to: $baseUrl");
      log("📦 Payload: $data");

      final visitorToken = await TokenStorage.getVisitorToken() ?? "";

      final response = await _dio.post(
        baseUrl,
        data: data,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "authtoken": '71523fdd8d26f585315b4233e39d9263',
            "visitortoken": visitorToken,
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      log("✅ Response Status: ${response.statusCode}");
      log("✅ Response Data: ${response.data}");

      if (response.statusCode == 200 &&
          response.data != null &&
          response.data['status'] == true) {
        final newHotels = response.data['data']['arrayOfHotelList'] ?? [];
        setState(() {
          hotels.addAll(newHotels);
          hasMore = newHotels.length == limit;
          offset += limit;
        });
      } else {
        log("⚠️ API returned error: ${response.data}");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("No hotels found or API returned false.")),
          );
        }
      }
    } on DioException catch (e) {
      log("❌ Dio Error: ${e.response?.data ?? e.message}");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Network or API error: ${e.message}")),
        );
      }
    } catch (e) {
      log("❌ Unexpected error: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Something went wrong")));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[200],
          ),
          child: IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        title: Text(
          widget.searchText,
          style: GoogleFonts.robotoMono(
            textStyle: TextStyle(fontSize: 18, color: Colors.black87),
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!isLoading &&
              hasMore &&
              scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
            _fetchHotels();
          }
          return false;
        },
        child: hotels.isEmpty && !isLoading
            ? const Center(child: Text("No results found"))
            : ListView.builder(
                itemCount: hotels.length + (isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == hotels.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final hotel = hotels[index];
                  final name = hotel['propertyName'] ?? "Unknown";
                  final city = hotel['propertyAddress']?['city'] ?? "";
                  final price =
                      hotel['propertyMinPrice']?['displayAmount'] ?? "";
                  final rating =
                      hotel['googleReview']?['data']?['overallRating']
                          ?.toString() ??
                      "-";
                  final imageUrl = hotel['propertyImage']?['fullUrl'] ?? "";

                  return HotelCard(
                    imageUrl: imageUrl,
                    name: name,
                    address: city,
                    price: price,
                    rating: rating,
                  );
                },
              ),
      ),
    );
  }
}
