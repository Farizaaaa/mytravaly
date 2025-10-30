import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/core/utils/token_storage.dart';
import 'package:mytravaly/features/hotel/presentation/pages/search_results_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final Dio _dio = Dio();
  bool _isLoading = false;
  Map<String, dynamic>? _searchResults;

  Future<void> _search(String input) async {
    if (input.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final visitorToken = await TokenStorage.getVisitorToken() ?? "";

      final response = await _dio.post(
        'https://api.mytravaly.com/public/v1/',
        options: Options(
          headers: {
            'authtoken': '71523fdd8d26f585315b4233e39d9263',
            'visitortoken': visitorToken,
          },
        ),
        data: {
          "action": "searchAutoComplete",
          "searchAutoComplete": {
            "inputText": input,
            "searchType": [
              "byCity",
              "byState",
              "byCountry",
              "byRandom",
              "byPropertyName",
            ],
            "limit": 10,
          },
        },
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        setState(() {
          _searchResults = response.data['data']['autoCompleteList'];
        });
      } else {
        setState(() => _searchResults = null);
      }
    } catch (e) {
      log("Error: $e");
      setState(() => _searchResults = null);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildCategorySection(String title, List<dynamic> results) {
    if (results.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...results.map((item) {
          final address = item['address'];
          String location = '';
          if (address != null) {
            location = [
              address['city'],
              address['state'],
              address['country'],
            ].where((e) => e != null && e.toString().isNotEmpty).join(', ');
          }
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              title: Text(item['valueToDisplay'] ?? ''),
              subtitle: location.isNotEmpty ? Text(location) : null,
              leading: const Icon(Icons.location_on_outlined),
              onTap: () {
                log("Search query: ${item['searchArray']}");
                final searchArray = item['searchArray'];
                final searchType = searchArray['type'];
                final searchQuery = List<String>.from(searchArray['query']);

                log("Search Type: $searchType");
                log("Search Query: $searchQuery");
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchResultsPage(
                      searchText: _controller.text,
                      searchQuery: searchQuery,
                      searchType: searchType,
                      // visitorToken:visitorToken,`
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
          left: 10,
          right: 10,
          top: 50,
          bottom: 10,
        ),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: "Search by hotel name, city, state, or country",
                filled: true,
                fillColor: Colors.grey.shade200,
                hintStyle: GoogleFonts.robotoMono(
                  textStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusColor: Colors.grey,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                if (value.length > 2) {
                  _search(value);
                } else {
                  setState(() => _searchResults = null);
                }
              },
            ),

            if (_isLoading)
              Container(
                height: 2,
                decoration: BoxDecoration(color: Colors.grey),
                child: LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey,
                ),
              ),
            Expanded(
              child: _searchResults == null
                  ? Center(
                      child: Text(
                        'Type to search hotels',
                        style: GoogleFonts.robotoMono(
                          textStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        if (_searchResults!['byPropertyName']?['present'] ==
                            true)
                          _buildCategorySection(
                            "Hotels",
                            _searchResults!['byPropertyName']['listOfResult'],
                          ),
                        if (_searchResults!['byStreet']?['present'] == true)
                          _buildCategorySection(
                            "Streets",
                            _searchResults!['byStreet']['listOfResult'],
                          ),
                        if (_searchResults!['byCity']?['present'] == true)
                          _buildCategorySection(
                            "Cities",
                            _searchResults!['byCity']['listOfResult'],
                          ),
                        if (_searchResults!['byState']?['present'] == true)
                          _buildCategorySection(
                            "States",
                            _searchResults!['byState']['listOfResult'],
                          ),
                        if (_searchResults!['byCountry']?['present'] == true)
                          _buildCategorySection(
                            "Countries",
                            _searchResults!['byCountry']['listOfResult'],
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
