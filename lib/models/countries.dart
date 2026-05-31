import 'dart:convert';


List<Country> parseCountries(String jsonText) {
  final list = json.decode(jsonText) as List;
  return list.map((item) => Country.fromRestApi(item)).toList();
}

class Country {
 
  final int?   id;       
  final String name;
  final String capital;
  final int    population;
  final String flagUrl;

//=========================================================================
// Constructor
//=========================================================================
  Country({
    this.id,
    required this.name,
    required this.capital,
    required this.population,
    required this.flagUrl,
  });

//=========================================================================
// Parse a country gikan sa RestCountries API response
//=========================================================================
  factory Country.fromRestApi(Map<String, dynamic> json) {
    final nameMap    = json['name']    as Map?;
    final capitalList = json['capital'] as List?;
    final flagsMap   = json['flags']   as Map?;

    return Country(
      name:       nameMap?['common']  ?? 'Unknown',
      capital:    (capitalList != null && capitalList.isNotEmpty)
                    ? capitalList[0]
                    : 'No capital',
      population: json['population']  ?? 0,
      flagUrl:    flagsMap?['png']    ?? '',
    );
  }

//=========================================================================
// Parse a country gikan sa PHP favorites API response
//=========================================================================
  factory Country.fromFavoritesApi(Map<String, dynamic> json) {
    return Country(
      id:         int.tryParse(json['id'].toString()),
      name:       json['name']       ?? 'Unknown',
      capital:    json['capital']    ?? 'No capital',
      population: int.tryParse(json['population'].toString()) ?? 0,
      flagUrl:    json['flag_url']   ?? '',
    );
  }
  
//=========================================================================
// Convert to JSON to send to PHP API
//=========================================================================

  Map<String, dynamic> toJson() {
    return {
      'name':       name,
      'capital':    capital,
      'population': population,
      'flag_url':   flagUrl,
    };
  }
}
