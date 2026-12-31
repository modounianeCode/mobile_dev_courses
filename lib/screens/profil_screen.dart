import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dev_mobile_courses/screens/login_screen.dart';
import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilScreen extends StatefulWidget {
  _profilState createState() => _profilState();
}

class _profilState extends State<ProfilScreen> {
  Uint8List? _imageBytes;
  final picker = ImagePicker();

  SharedPreferences? preferences;

  Future<void> initializePreference() async {
    preferences = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    initializePreference().whenComplete(() {
      placeImage();
    });
  }

  Future<void> placeImage() async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    preferences = prefs;
    final imageData = prefs.getString('profilImageData');
    if (imageData != null && imageData.isNotEmpty) {
      try {
        final bytes = base64Decode(imageData);
        if (!mounted) return;
        setState(() {
          _imageBytes = bytes;
        });
        return;
      } catch (e) {
        print('Image de profil invalide: $e');
      }
    }

    if (!kIsWeb) {
      final imagePath = prefs.getString('profilImage');
      if (imagePath != null && imagePath.isNotEmpty) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Profil",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      child: ClipOval(
                        child: _imageBytes == null
                            ? Image.asset(
                                'assets/images/modou.jpg',
                                width: 200,
                                height: 200,
                                fit: BoxFit.cover,
                              )
                            : Image.memory(
                                _imageBytes!,
                                width: 200,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    'assets/images/modou.jpg',
                                    width: 200,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: -25,
                    child: RawMaterialButton(
                      onPressed: () {
                        _showSelectionDialog();
                      },
                      elevation: 2,
                      fillColor: Color(0xFFF5F6F9),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.blueGrey,
                      ),
                      padding: EdgeInsets.all(15),
                      shape: CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.all(20),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          color: Color(0xFFBFECFF).withOpacity(0.05),
                          child: ListTile(
                            title: Text(
                              "Mon compte",
                              style: TextStyle(color: Colors.red),
                            ),
                            leading: Icon(
                              Icons.person_outline,
                              color: Colors.red,
                            ),
                            trailing: Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.red,
                            ),
                            onTap: () {
                              _showDialog(context);
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          color: Color(0xFFBFECFF).withOpacity(0.05),
                          child: ListTile(
                            title: Text(
                              "Déconnexion",
                              style: TextStyle(color: Colors.red),
                            ),
                            leading: Icon(Icons.exit_to_app, color: Colors.red),
                            trailing: Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.red,
                            ),
                            onTap: () {
                              Navigator.of(
                                context,
                                rootNavigator: true,
                              ).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (BuildContext context) {
                                    return LoginScreen();
                                  },
                                ),
                                (_) => false,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _makingPhoneCall() async {
    var url = Uri.parse("tel:" + "704202535");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  _showDialog(BuildContext context) {
    var user = jsonDecode(preferences!.getString('currentUser') ?? '{}');
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        double width = MediaQuery.of(context).size.width * 0.30;
        return Container(
          height: MediaQuery.of(context).size.height * 0.30,
          width: MediaQuery.of(context).size.width * 0.30,
          child: AlertDialog(
            insetPadding: EdgeInsets.zero,
            clipBehavior: Clip.antiAliasWithSaveLayer,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(top: 5, bottom: 5),
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  child: Align(
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Text(
                          "Informations",
                          style: TextStyle(
                            fontFamily: "Montserrat-Bold",
                            fontSize: 15,
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(height: 5),
                        RichText(
                          text: TextSpan(
                            text: "${user['prenom']} ${user['nom']}:",
                            style: TextStyle(
                              fontFamily: "Montserrat-Bold",
                              color: Colors.black,
                              fontSize: 12,
                            ),
                            children: [
                              TextSpan(
                                text: "${user['sexe']}",
                                style: TextStyle(
                                  fontFamily: "Montserrat-Bold",
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10),
              ],
            ),
            content: Container(
              width: MediaQuery.of(context).size.width,
              child: SingleChildScrollView(
                child: ListBody(
                  children: [
                    Card(
                      margin: const EdgeInsets.only(left: 0, right: 0),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 5, right: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: width,
                                  child: Text(
                                    "Adresse: ",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: "Montserrat",
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  "${user['adresse'] ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black,
                                    fontFamily: "Montserrat-Bold",
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  width: width,
                                  child: Text(
                                    "Téléphone",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: "Montserrat",
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  "${user['telephone'] ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black,
                                    fontFamily: "Montserrat-Bold",
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  width: width,
                                  child: Text(
                                    "Email",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: "Montserrat",
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  "${user['email'] ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black,
                                    fontFamily: "Montserrat-Bold",
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    child: Text("Fermer", style: TextStyle(fontSize: 14)),
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.red),
                      shape: MaterialStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: Colors.white),
                        ),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future selectOrTakePhoto(ImageSource imageSource) async {
    try {
      final pickedFile = await picker.pickImage(
        source: imageSource,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (pickedFile == null) {
        print("No photo was selected or taken");
        return;
      }

      final bytes = await pickedFile.readAsBytes();
      final prefs = preferences ?? await SharedPreferences.getInstance();
      preferences = prefs;
      await prefs.setString('profilImageData', base64Encode(bytes));
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
      });
    } catch (e) {
      print("Erreur lors de la sélection de la photo: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("Impossible de charger l'image : $e"),
        ),
      );
    }
  }

  Future _showSelectionDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text("Séléctionner votre photo"),
          children: [
            SimpleDialogOption(
              child: Text("Galerie"),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await selectOrTakePhoto(ImageSource.gallery);
              },
            ),
            SimpleDialogOption(
              child: Text("Appareil photo"),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await selectOrTakePhoto(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }
}
