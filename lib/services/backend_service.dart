import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:dev_mobile_courses/models/country.dart';

class BackendService {
  static const String apiUrl = 'https://countriesnow.space/api/v0.1/countries/info''?returns=population,area,flag,iso2,iso3,phone_code,capital';
  static const String populationUrl =
      'https://api.worldbank.org/v2/country/all/indicator/SP.POP.TOTL?format=json&per_page=400&mrnev=1';
  static const String areaUrl =
      'https://api.worldbank.org/v2/country/all/indicator/AG.SRF.TOTL.K2?format=json&per_page=400&mrnev=1';

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0.0;
  }

  static Future<Map<String, double>> _fetchWorldBankValues(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return {};

      final body = jsonDecode(response.body);
      if (body is! List || body.length < 2 || body[1] is! List) return {};

      final values = <String, double>{};
      for (final row in body[1] as List) {
        if (row is! Map) continue;
        final iso3 = row['countryiso3code'];
        final value = row['value'];
        if (iso3 is String && iso3.length == 3 && value is num) {
          values[iso3.toUpperCase()] = value.toDouble();
        }
      }
      return values;
    } catch (e) {
      print('Erreur World Bank: $e');
      return {};
    }
  }

  static Future<dynamic> getCountries() async {
    try {
      print("Récupération des données des pays");
      final results = await Future.wait<dynamic>([
        http
            .get(Uri.parse(apiUrl), headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 30)),
        _fetchWorldBankValues(populationUrl),
        _fetchWorldBankValues(areaUrl),
      ]);

      final response = results[0] as http.Response;
      final populationByIso3 = results[1] as Map<String, double>;
      final areaByIso3 = results[2] as Map<String, double>;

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
        final flag = item['flag'];
        final iso2 = item['iso2'];
        final iso3 = item['iso3'];
        final iso3Code = iso3 is String ? iso3.toUpperCase() : '';
        final flagUrl = flag is String && flag.isNotEmpty
            ? flag
            : iso2 is String && iso2.isNotEmpty
                ? 'https://flagcdn.com/${iso2.toLowerCase()}.svg'
                : '';

        return Country(
          name: item['name'] ?? 'Inconnu',
          capital: capital?.toString().isNotEmpty == true
              ? capital.toString()
              : "N/A",
          population: populationByIso3[iso3Code] ?? _toDouble(item['population']),
          area: areaByIso3[iso3Code] ?? _toDouble(item['area']),
          flagUrl: flagUrl,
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
