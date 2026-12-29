import 'dart:io';
import 'package:dev_mobile_courses/screens/profil_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/main.dart';
import 'package:dev_mobile_courses/screens/communaute_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class MenuDrawer extends StatelessWidget {
  MenuDrawer({Key? key});

  appeler() async {
    var numeroServiceClient = "+221 70 420 15 35";
    launch("tel:" + numeroServiceClient);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Center(
              child: CircleAvatar(
                backgroundImage: AssetImage("assets/images/modou.jpg"),
                radius: 90,
              ),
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
            title: Text("Service Client"),
            leading: Icon(Icons.call),
            onTap: () {
              appeler();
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
