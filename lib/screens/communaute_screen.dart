import 'dart:io';
import 'dart:math';

import 'package:dev_mobile_courses/models/personne.dart';
import 'package:dev_mobile_courses/services/database_helper.dart';
import 'package:dev_mobile_courses/widgets/bottomNav.dart';
import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class PageCommunaute extends StatefulWidget {
  PageCommunauteState createState() => PageCommunauteState();
}

class PageCommunauteState extends State<PageCommunaute> {
  List<Personne> listePersonnes = [];
  final _formkey = GlobalKey<FormState>();
  final _nomEditController = TextEditingController();
  final _metierEditController = TextEditingController();
  final _telephoneEditController = TextEditingController();
  File? _image;
  final picker = ImagePicker();
  String imagePhath = 'assets/images/modou.jpg';

  @override
  void initState() {
    super.initState();
    getPersonnes();
  }

  getPersonnes() async {
    DatabaseHelper.instance.getAllPersonnes().then((result) {
      if (result != -1) {
        setState(() {
          listePersonnes = result;
        });
      }
    });
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    }
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      bottomNavigationBar: BottomNav(indexSelection: 1),
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Page Communauté",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: listePersonnes.length == 0
          ? Center(
              heightFactor: 10,
              child: Text("Aucune personne n'est ajouté pour l'instant"),
            )
          : builListView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addPersonne();
        },
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
      ),
    );
  }

  ListView builListView() {
    return ListView.separated(
      itemCount: listePersonnes.length,
      itemBuilder: (context, index) {
        final pers = listePersonnes.elementAt(index);
        final item = listePersonnes.elementAt(index).nom;

        return Container(
          key: Key(pers.id.toString()),
          child: getLisTile(index, context, item),
        );
      },
      separatorBuilder: (BuildContext context, int index) =>
          const Divider(color: Colors.red),
    );
  }

  ListTile getLisTile(int index, BuildContext context, String item) {
    Personne pers = listePersonnes[index];
    return ListTile(
      title: Text("${pers.nom}"),
      subtitle: Text(pers.metier + " Tel.:${pers.telephone}"),
      leading: CircleAvatar(
        backgroundImage: _getImageProvider(pers.imageProfil),
      ),
      trailing: IconButton(
        icon: Icon(Icons.delete, color: Colors.red),
        onPressed: () {
          DatabaseHelper.instance.deletePersonne(pers.id);
          setState(() {
            listePersonnes.removeAt(index);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$item a été supprimé de la liste')),
          );
        },
      ),
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) =>
              getAlertDialogInfosPersonne(pers, context),
        );
      },
    );
  }

  AlertDialog getAlertDialogInfosPersonne(Personne pers, BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.red,
      title: Text(
        "Détails des informations",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      content: getAlerDialogsDetailInfos(pers),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text("OK", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  getAlerDialogsDetailInfos(Personne pers) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  backgroundImage: _getImageProvider(pers.imageProfil),
                  radius: 90,
                ),
                Text(
                  pers.nom,
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.linear(2.0),
                  style: TextStyle(color: Colors.white),
                ),
                Text(
                  pers.metier,
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.linear(2.0),
                  style: TextStyle(color: Colors.white),
                ),
                Text(
                  pers.telephone.toString(),
                  textAlign: TextAlign.center,
                  textScaler: TextScaler.linear(2.0),
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  addPersonne() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Ajouter une personne"),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          child: ClipOval(
                            child: _image == null
                                ? Image.asset(
                                    'assets/images/modou.jpg',
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    _image!,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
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
                          elevation: 2.0,
                          fillColor: Color(0xFFF5F6F9),
                          child: Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.blueGrey,
                          ),
                          padding: EdgeInsets.all(15.0),
                          shape: CircleBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                Form(
                  key: _formkey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nomEditController,
                        validator: (String? value) {
                          if (value!.length == 0) {
                            return "le champs ne doit pas etre vide";
                          }
                          return null;
                        },
                        keyboardType: TextInputType.text,
                        onChanged: (value) {},
                        decoration: const InputDecoration(
                          labelText: 'Nom complet',
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      TextFormField(
                        controller: _metierEditController,
                        validator: (String? value) {
                          if (value!.length == 0) {
                            return "le champs ne doit pas etre vide";
                          }
                          return null;
                        },
                        keyboardType: TextInputType.text,
                        onChanged: (value) {},
                        decoration: InputDecoration(
                          labelText: 'Métier',
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _telephoneEditController,
                        validator: (String? value) {
                          if (value!.length == 0) {
                            return "le champs ne doit pas etre vide";
                          }
                          return null;
                        },
                        keyboardType: TextInputType.number,
                        onChanged: (value) {},
                        decoration: InputDecoration(
                          labelText: 'Téléphone',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: 50,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ElevatedButton(
                            child: Text(
                              "Enregister",
                              style: TextStyle(fontSize: 14),
                            ),
                            onPressed: () {
                              _handleSubmit(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                              textStyle: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Fermer',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future _showSelectionDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text('Selectionner votre photo'),
          children: <Widget>[
            SimpleDialogOption(
              child: Text('Galerie'),
              onPressed: () async {
                await selectOrTakePhoto(ImageSource.gallery);
                Navigator.of(context).pop();
              },
            ),
            SimpleDialogOption(
              child: Text('Appareil photo'),
              onPressed: () async {
                await selectOrTakePhoto(ImageSource.camera);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future selectOrTakePhoto(ImageSource imageSource) async {
    final pickedFile = await picker.pickImage(source: imageSource);
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
        imagePhath = pickedFile.path;
      } else {
        print('No photo was selected or taken');
      }
    });
  }

  Future<void> _handleSubmit(BuildContext context) async {
    try {
      if (_formkey.currentState!.validate()) {
        AlertDialog alert = AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(backgroundColor: Colors.red),
              Container(
                margin: const EdgeInsets.only(left: 10),
                child: Text("Enregistrement en cours..."),
              ),
            ],
          ),
        );
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (BuildContext context) {
            return alert;
          },
        );

        Personne pers = Personne(
          Random().nextInt(100),
          _nomEditController.text.trim(),
          _metierEditController.text.trim(),
          int.parse(_telephoneEditController.text.trim()),
          imagePhath,
        );
        DatabaseHelper.instance.insertPersonne(pers);

        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text('Enregistremment effectué avec success'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PageCommunaute(),
                      ),
                    );
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (error) {
      print(error);
    }
  }
}
