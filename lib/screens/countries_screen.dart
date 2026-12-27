import 'package:dev_mobile_courses/models/country.dart';
import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/screens/countries_screen.dart';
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
    BackendService.getCountries().then((value) {
      if (value == -1) {
        Navigator.pop(context);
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
    });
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
                  Text("Population: ${countries[index].population}"),
                ],
              ),
              leading: ClipOval(
                child: Container(
                  width: 50,
                  height: 50,
                  child: SvgPicture.network(
                    countries[index].flagUrl,
                    fit: BoxFit.cover,
                  ),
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

class CountryDetailScreen extends StatelessWidget {
  final Country country;
  CountryDetailScreen({required this.country});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width * 0.36;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: Text(
          "${country.name}",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 40),
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height / 2,
              child: SvgPicture.network(
                country.flagUrl,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 20),
              width: MediaQuery.of(context).size.width,
              child: SingleChildScrollView(
                child: ListBody(
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),

                        side: BorderSide(
                          color: Colors.grey[400]!,width: 1,
                        )
                      ),
                      child: Padding(padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: width,
                                child: Text(
                                  'Capital',
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                    fontFamily: "Montserrat",
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Flexible(child: Text(
                                "${country.capital}",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Montserrat-Bold",
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ))
                            ],
                          ),
                          SizedBox(height: 10,),
                          Row(
                            children: [
                              Container(
                                width: width,
                                child: Text(
                                  "Population: ",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Flexible(child: 
                              Text(
                                "${country.population}",
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 13
                                ),
                              ))
                            ],
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              Container(
                                width: width,
                                child: Text(
                                  "Surface: ",
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.red,
                                    fontFamily: "Montserrat",
                                    fontWeight: FontWeight.bold
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Flexible(child: 
                              Text(
                                "${country.area}",
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: "Montserrat-Bold",
                                  fontSize: 13
                                ),
                                overflow: TextOverflow.ellipsis,
                              ))
                            ],
                          )
                        ],
                      ),),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
