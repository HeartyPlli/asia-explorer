// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import '../models/countries.dart';
import '../api_service/api_service.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final ApiService api = ApiService();

  List<Country> favorites = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }


//===================================================================================================
// READ
//===================================================================================================
  Future<void> loadFavorites() async {
    setState(() { isLoading = true; errorMessage = ''; });

    try {
      final data = await api.getFavorites();
      setState(() {
        favorites = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Could not load favorites T^T...';
        isLoading    = false;
      });
    }
  }

//===================================================================================================
//DELETE
//===================================================================================================
  Future<void> deleteFavorite(Country country) async {

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Favorite'),
        content: Text('Are you sure `>`? You want to remove ${country.name} from favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // cancel
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),  // confirm
            child: const Text('Remove', style: TextStyle(color: Color.fromARGB(255, 59, 42, 36))),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final message = await api.deleteFavorite(country.id!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: const Color.fromARGB(255, 56, 44, 39)),
      );
      loadFavorites();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

//===================================================================================================
//UPDATE
//===================================================================================================
 
  Future<void> showEditDialog(Country country) async {
    final nameController     = TextEditingController(text: country.name);
    final capitalController  = TextEditingController(text: country.capital);
    final popController      = TextEditingController(text: country.population.toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Favorite'),
        content: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Country Name'),
            ),
            TextField(
              controller: capitalController,
              decoration: const InputDecoration(labelText: 'Capital'),
            ),
            TextField(
              controller: popController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Population'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 209, 96, 134),
            ),
            onPressed: () async {
              final updated = Country(
                id:         country.id,
                name:       nameController.text.trim(),
                capital:    capitalController.text.trim(),
                population: int.tryParse(popController.text) ?? country.population,
                flagUrl:    country.flagUrl,
              );

              Navigator.pop(context);

              try {
                final message = await api.updateFavorite(updated);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: const Color.fromARGB(255, 209, 96, 134),
                  ),
                );
                loadFavorites(); 
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

//===================================================================================================
//Appbar
//===================================================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0DDD0),

      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Display',
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 209, 96, 134),
        actions: [

          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: loadFavorites,
          ),
        ],
      ),

      body: buildContent(),
    );
  }

//===================================================================================================
//Result sa fav add
//===================================================================================================
  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadFavorites,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }
    if (favorites.isEmpty) {
      return const Center(
        child: Text(
          'No favorites yet!\nGo to Search and tap ♡ on a country.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }
    return buildList();
  }

//===================================================================================================
//Listview builder
//===================================================================================================

  Widget buildList() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final country = favorites[index];
        return buildCard(country);
      },
    );
  }

//===================================================================================================
//Container design
//===================================================================================================
  Widget buildCard(Country country) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pink.shade300),
      ),
      child: Row(
        children: [
//===================================================================================================
//Flag
//===================================================================================================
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

//===================================================================================================
//Content
//===================================================================================================     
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
                    color: Color.fromARGB(255, 48, 27, 18),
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
//Icon
//===================================================================================================
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            tooltip: 'Edit',
            onPressed: () => showEditDialog(country),
          ),

          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Delete',
            onPressed: () => deleteFavorite(country),
          ),
        ],
      ),
    );
  }
}
