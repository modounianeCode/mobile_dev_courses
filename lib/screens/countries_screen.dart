import 'package:dev_mobile_courses/models/country.dart';
import 'package:dev_mobile_courses/screens/country_detail_screen.dart';
import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/widgets/alertMessage.dart';
import 'package:dev_mobile_courses/services/backend_service.dart';
import 'package:dev_mobile_courses/widgets/bottomNav.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({Key? key}) : super(key: key);

  CountriesScreenState createState() => CountriesScreenState();
}

class CountriesScreenState extends State<CountriesScreen> {
  List<Country> countries = [];

  @override
  void initState() {
    super.initState();
    getCountries();
  }

  getCountries() async {
    final value = await BackendService.getCountries();
    if (!mounted) return;
    if (value == -1) {
      showMessageDialog(
        context,
        'Erreur au niveau de l\'api',
        'Votre api a un problème',
      );
    } else {
      setState(() {
        countries = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      bottomNavigationBar: BottomNav(indexSelection: 2),
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Les pays du monde",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: countries.length != 0 ? _showCountries(countries) : _showProgress(),
    );
  }

  Widget _showProgress() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            backgroundColor: Colors.red,
            valueColor: AlwaysStoppedAnimation(Colors.black),
          ),
          Container(
            margin: const EdgeInsets.only(left: 10),
            child: const Text(
              "Chargement...",
              style: TextStyle(fontSize: 12, color: Colors.blue),
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _showCountries(List<Country> countries) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: countries.length,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.all(0),
          child: Card(
            child: ListTile(
              contentPadding: EdgeInsets.all(0),
              title: Text(
                '${countries[index].name}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Capitale: ${countries[index].capital}"),
                  Text(
                    "Population: ${countries[index].population > 0 ? countries[index].population.toStringAsFixed(0) : 'N/A'}",
                  ),
                ],
              ),
              leading: ClipOval(
                child: Container(
                  width: 50,
                  height: 50,
                  child: countries[index].flagUrl.isNotEmpty
                      ? SvgPicture.network(
                          countries[index].flagUrl,
                          fit: BoxFit.cover,
                          placeholderBuilder: (_) => const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : const Icon(Icons.flag, size: 35),
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CountryDetailScreen(country: countries[index]),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
