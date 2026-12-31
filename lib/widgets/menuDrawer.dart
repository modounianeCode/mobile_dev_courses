import 'dart:convert';
import 'dart:io';

import 'package:dev_mobile_courses/main.dart';
import 'package:dev_mobile_courses/screens/communaute_screen.dart';
import 'package:dev_mobile_courses/screens/profil_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class MenuDrawer extends StatefulWidget {
  MenuDrawer({Key? key}) : super(key: key);
  MenuDrawerState createState() => MenuDrawerState();
}

class MenuDrawerState extends State<MenuDrawer> {
  SharedPreferences? preferences;
  var user;
  var _image;
  String item = '';

  @override
  initState() {
    super.initState();
    initializePreference().whenComplete(() {
      recupeDataInPreferences();
    });
  }

  Future<void> initializePreference() async {
    preferences = await SharedPreferences.getInstance();
  }

  recupeDataInPreferences() async {
    String imageDecode = '';

    imageDecode = preferences!.getString('profilImage') == null
        ? ''
        : preferences!.getString('profilImage')!;

    if (imageDecode != '') {
      if (await File(imageDecode).exists()) {
        setState(() {
          _image = File(imageDecode);
        });
      }
    }

    String userDecode = preferences!.getString('currentUser') == null
        ? ''
        : preferences!.getString('currentUser')!;
    if (userDecode != '') {
      setState(() {
        user = jsonDecode(userDecode);
      });
    }
  }

  appeler() async {
    var numeroSerciceClient = "+221 70 420 15 35";
    launch("tel:" + numeroSerciceClient);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Column(
              children: [
                Center(
                  child: _image == null
                      ? CircleAvatar(
                          backgroundImage: AssetImage(
                            "assets/images/modou.jpg",
                          ),
                          backgroundColor: Colors.blue.shade700,
                          radius: 50,
                        )
                      : CircleAvatar(
                          backgroundImage: FileImage(_image),
                          radius: 50,
                        ),
                ),
                Center(
                  child: user == null
                      ? Container()
                      : Text(
                          '${user['prenom']} ${user['nom']}',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                Center(
                  child: user == null
                      ? Container()
                      : Text(
                          '${user['email']}',
                          style: TextStyle(fontSize: 15, color: Colors.black),
                        ),
                ),
              ],
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white, Colors.red]),
            ),
          ),
          ListTile(
            title: Text("Accueil"),
            leading: Icon(Icons.home),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageAccueil()),
              );
            },
          ),
          ListTile(
            title: Text("Communauté"),
            leading: Icon(Icons.person),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PageCommunaute()),
              );
            },
          ),
          ListTile(
            title: Text("Profil"),
            leading: Icon(Icons.manage_accounts),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilScreen()),
              );
            },
          ),
          ListTile(
            title: Text("Service Client"),
            leading: Icon(Icons.call),
            onTap: () {
              appeler();
            },
          ),
          ListTile(
            title: Text("Quitter"),
            leading: Icon(Icons.exit_to_app),
            onTap: () {
              exit(0);
            },
          ),
        ],
      ),
    );
  }
}
