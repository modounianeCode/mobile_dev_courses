import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:dev_mobile_courses/models/country.dart';

class BackendService {
  static const String apiUrl =
      "https://countriesnow.space/api/v0.1/countries/info?returns=population,area,flag,iso2,iso3,phone_code,capital";

  static Future<dynamic> getCountries() async {
    try {
      print("Récupération des données des pays");
      final response = await http
          .get(Uri.parse(apiUrl), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));

      print('HTTP: ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception("Erreur HTTP ${response.statusCode}");
      }
      final body = jsonDecode(response.body);

      if (body['error'] == true) {
        throw Exception(body['msg'] ?? 'Erreur API');
      }

      final List<dynamic> items = body['data'];

      final countries = items.map((item) {
        final capital = item['capital'];
        final population = item['population'];
        final area = item['area'];

        return Country(
          name: item['name'] ?? 'Inconnu',
          capital: capital?.toString().isNotEmpty == true
              ? capital.toString()
              : "N/A",
          population: population is num
              ? population.toDouble()
              : double.tryParse('$population') ?? 0.0,
          area: area is num ? area.toDouble() : double.tryParse('$area') ?? 0.0,
          flagUrl: item['flag'],
        );
      }).toList();

      countries.sort(((a, b) => a.name.compareTo(b.name)));
      print('Pays récupérés: ${countries.length}');
      return countries;
    } catch (e, stackTrace) {
      print("Erreur BackendService: $e");
      print(stackTrace);
      return -1;
    }
  }
}
