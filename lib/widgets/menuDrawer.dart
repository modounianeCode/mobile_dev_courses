import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dev_mobile_courses/main.dart';
import 'package:dev_mobile_courses/screens/communaute_screen.dart';
import 'package:dev_mobile_courses/screens/profil_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
  Uint8List? _imageBytes;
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
    final imageData = preferences!.getString('profilImageData') ?? '';
    if (imageData.isNotEmpty) {
      try {
        final bytes = base64Decode(imageData);
        if (!mounted) return;
        setState(() {
          _imageBytes = bytes;
        });
      } catch (e) {
        print('Image de profil invalide: $e');
      }
    } else if (!kIsWeb) {
      final imagePath = preferences!.getString('profilImage') ?? '';
      if (imagePath.isNotEmpty) {
        final file = File(imagePath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (!mounted) return;
          setState(() {
            _imageBytes = bytes;
          });
        }
      }
    }

    final userDecode = preferences!.getString('currentUser') ?? '';
    if (userDecode.isNotEmpty) {
      if (!mounted) return;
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
          SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.red],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    backgroundImage: _imageBytes == null
                        ? AssetImage("assets/images/modou.jpg")
                        : MemoryImage(_imageBytes!),
                    backgroundColor: Colors.blue.shade700,
                    radius: 45,
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      '${user['prenom']} ${user['nom']}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${user['email']}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, color: Colors.black),
                    ),
                  ],
                ],
              ),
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
