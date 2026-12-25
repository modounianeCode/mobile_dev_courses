import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/widgets/bottomNav.dart';
import 'package:dev_mobile_courses/models/personne.dart';

class PageCommunaute extends StatefulWidget {
  PageCommunauteState createState() => PageCommunauteState();
}

class PageCommunauteState extends State<PageCommunaute> {
  getAlertDialogsDetailsInfos(Personne pers) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(pers.imageProfil),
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

  AlertDialog getAlertDialogInfosPersonne(Personne pers, BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.red,
      title: Text(
        "Détails des informations",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      content: getAlertDialogsDetailsInfos(pers),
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

  ListTile getLisTile(int index, BuildContext context, String item) {
    Personne pers = listePersonnes[index];
    return ListTile(
      title: Text("${pers.nom}"),
      subtitle: Text(pers.metier + " Tel.:${pers.telephone}"),
      leading: CircleAvatar(backgroundImage: NetworkImage(pers.imageProfil)),
      trailing: IconButton(
        icon: Icon(Icons.delete, color: Colors.red),
        onPressed: () {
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

  ListView buildListView() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final pers = listePersonnes.elementAt(index);
        final item = listePersonnes.elementAt(index).nom;

        return Container(
          key: Key(pers.id.toString()),
          child: getLisTile(index, context, item),
        );
      },
      itemCount: listePersonnes.length,
      separatorBuilder: (BuildContext context, int index) =>
          const Divider(color: Colors.red),
    );
  }

  List<Personne> listePersonnes = [
    Personne(
      1,
      "Baye Niass",
      "Chef religieux",
      221778889999,
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTgbALOjBjXb0NiIMZ1Nn3ERGlGzvMssGgHcJwNJobM0FcZgjb_If4VFI6HzQ6JwVsOCut8aEavXCpC5l3oFEQLKdaw6_oq_VbTOu-5tvFQ&s=10",
    ),
    Personne(
      2,
      "Imam Malick",
      "Savant Fiqh",
      221760000000,
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQt-5I9AJVnCEjAiqKvhZ3WSYV6jZNZGw0ICEotmZgHYNwcaID3fCt7ZdLQZoxuuwfrXWiVscw6f5nP79_rUvT7GLySPe52OMIX6zkoCwq2&s=10",
    ),
    Personne(
      3,
      "Issac Newton",
      "Physician",
      221701111111,
      "https://encrypted-tbn0.gstatic.com/licensed-image?q=tbn:ANd9GcRpGcvvt8nFOdnaBW0XtwU82bZRus4R1AFNnyHlpwDxyWGswXYq691VH9t8Ku16Ip0Ig55Iq3BCy6vtJ1VeSeITF7qH0HNJ9KoNtVQJs2RuSdFqBYlvj2TYo0cKmvfoiVGzCjR5Q8Os0RM&s=19",
    ),
    Personne(
      4,
      "John McCarthy",
      "Mathématician et Informaticien",
      755555555,
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSkAObIrF2GFU2h1dXcVj52L41lcTXgRITjE9A_fEsWNn73ubbgNU8DTx56sP6oyW7Gxo_7LKa7ugShszeGEQsqH_ar7kTSGTMUtmf-GtE6&s=10",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      bottomNavigationBar: BottomNav(indexSelection: 1),
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Page communauté",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: buildListView(),
    );
  }
}
