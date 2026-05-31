

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/countries.dart';

class ApiService {

  static const String countriesUrl ='https://restcountries.com/v3.1/region/asia';

  static const String favoritesUrl ='http://localhost/Api_CRUD/favorites.php';
     
//=========================================================================
// ── READ countries from RestCountries API ─────────────────
//=========================================================================

  Future<List<Country>> getCountries() async {
    final response = await http.get(Uri.parse(countriesUrl));

    if (response.statusCode == 200) {
      return parseCountries(response.body);
    } else {
      throw Exception('Could not load countries T^T.\n Check your internet...');
    }
  }
//=========================================================================
// ── READ all favorites from our PHP API ───────────────────
//=========================================================================

  Future<List<Country>> getFavorites() async {
    final response = await http.get(Uri.parse(favoritesUrl));

    if (response.statusCode == 200) {
      final list = json.decode(response.body) as List;
      return list.map((item) => Country.fromFavoritesApi(item)).toList();
    } else {
      throw Exception('Could not load favorites.');
    }
  }
//=========================================================================
// ── CREATE — save a country to favorites ──────────────────
//=========================================================================
  Future<String> addFavorite(Country country) async {
    final response = await http.post(
      Uri.parse(favoritesUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(country.toJson()),
    );

//=========================================================================
// Message from php
//=========================================================================
    final result = json.decode(response.body);
    return result['message'] ?? result['error'] ?? 'Done';
  }

//=========================================================================
// ── UPDATE — edit an existing favorite ────────────────────
//=========================================================================

  Future<String> updateFavorite(Country country) async {
    final response = await http.put(
      Uri.parse('$favoritesUrl?id=${country.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(country.toJson()),
    );

    final result = json.decode(response.body);
    return result['message'] ?? result['error'] ?? 'Done';
  }
  
//=========================================================================
// ── DELETE — remove a favorite ────────────────────────────
//=========================================================================
  Future<String> deleteFavorite(int id) async {
    final response = await http.delete(
      Uri.parse('$favoritesUrl?id=$id'),
    );

    final result = json.decode(response.body);
    return result['message'] ?? result['error'] ?? 'Done';
  }
}
