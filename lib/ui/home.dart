// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../models/countries.dart';
import '../api_service/api_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final ApiService api = ApiService();

  List<Country> allCountries = [];
  List<Country> visibleCountries = [];

  bool isLoading = true;
  String errorMessage = '';

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCountries();
  }

//===================================================================================================
//Load countries from the API
//===================================================================================================
  Future<void> loadCountries() async {
    try {
      final data = await api.getCountries();
      setState(() {
        allCountries = data;
        visibleCountries = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load countries T^T. \nCheck your internet.';
        isLoading = false;
      });
    }
  }

//===================================================================================================
//Filter countries by search text
//===================================================================================================
  void filterCountries(String query) {
    setState(() {
      visibleCountries = allCountries
          .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

//===================================================================================================
// Add a country to favorites
//===================================================================================================
  Future<void> saveToFavorites(Country country) async {
    try {
      final message = await api.addFavorite(country);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color.fromARGB(255, 202, 124, 150),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color.fromARGB(255, 94, 66, 55)),
      );
    }
  }

//===================================================================================================
// Design sa Search Page
//===================================================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0DDD0),
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(10), 
          child: const Text(
            'Asia Explorer',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Display',
            ),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 209, 96, 134),
      ),

//===================================================================================================
// Search Bar
//===================================================================================================
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: filterCountries, 
              decoration: InputDecoration(
                hintText: 'Search country...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

//===================================================================================================
// Country Count
//===================================================================================================
          if (!isLoading && errorMessage.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Countries: ${visibleCountries.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 53, 29, 18),
                    fontFamily: 'Display',
                  ),
                ),
              ),
            ),

          const SizedBox(height: 20),


          Expanded(child: buildContent()),
        ],
      ),
    );
  }

//===================================================================================================
// Search Result
//===================================================================================================
  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage.isNotEmpty) {
      return Center(child: Text(errorMessage));
    }
    if (visibleCountries.isEmpty) {
      return const Center(child: Text('No countries found.'));
    }
    return buildList();
  }

//===================================================================================================
// Listview Builder
//===================================================================================================
  Widget buildList() {
    return ListView.builder(
      itemCount: visibleCountries.length,
      itemBuilder: (context, index) {
        final country = visibleCountries[index];
        return buildCard(country);
      },
    );
  }

//===================================================================================================
// Container sa Country
//===================================================================================================
  Widget buildCard(Country country) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color.fromARGB(255, 175, 71, 106)),
      ),
      child: Row(
        children: [
          // flag
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              country.flagUrl,
              width: 55,
              height: 35,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.flag),
            ),
          ),

          const SizedBox(width: 10),

    
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  country.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: 'DM',
                    color: Color(0xFF2A1208),
                  ),
                ),
                const SizedBox(height: 4),
                Text('Capital: ${country.capital}',
                    style: const TextStyle(fontSize: 12, fontFamily: 'DM')),
                Text('Population: ${country.population}',
                    style: const TextStyle(fontSize: 12, fontFamily: 'DM')),
              ],
            ),
          ),

//===================================================================================================
// Icon Heart
//===================================================================================================
          IconButton(
            icon: const Icon(Icons.favorite_border,
                color: Color.fromARGB(255, 209, 96, 134)),
            tooltip: 'Save to Favorites',
            onPressed: () => saveToFavorites(country),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
