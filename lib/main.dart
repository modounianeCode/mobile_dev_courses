import 'package:dev_mobile_courses/firebase_options.dart';
import 'package:dev_mobile_courses/screens/login_screen.dart';
import 'package:dev_mobile_courses/widgets/menuDrawer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/widgets/bottomNav.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "App",
      home: LoginScreen(),
    );
  }
}

class PageAccueil extends StatefulWidget {
  PageAccueilState createState() => PageAccueilState();
}

class PageAccueilState extends State<PageAccueil> {
  int _nbreDeLikes = 0;
  int _dislikeNbre = 0;

  incrementerLike() {
    setState(() {
      _nbreDeLikes++;
    });
  }

  incrementerdislike() {
    setState(() {
      _dislikeNbre++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      bottomNavigationBar: BottomNav(indexSelection: 0),
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          "Page Accueil",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset("assets/images/modou.jpg"),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Il s\'appelle Modou Niane\n'
                'C’est un jeune étudiant en informatique souriant, confiant et passionné. Installé dans une salle de laboratoire informatique moderne, il travaille activement sur son ordinateur portable, connecté à un grand écran externe affichant du code de programmation.\nÀ côté de lui se trouvent un cahier de notes ouvert, une tasse de café et son badge étudiant, témoignant d\'un environnement de travail sérieux et organisé.\nVêtu d’une chemise soignée à carreaux violets et d\'un jean, il affiche une posture à la fois professionnelle et accessible. '
                'Son regard déterminé et son large sourire reflètent sa motivation et son enthousiasme face aux défis techniques, qu\'il s\'agisse de développement logiciel ou de résolution d\'algorithmes (comme le suggèrent les schémas tracés sur le tableau blanc derrière lui). '
                'C\'est le portrait type d\'un futur ingénieur ou développeur investi dans sa réussite académique et prêt à collaborer en équipe.',
                softWrap: true,
                style: TextStyle(color: Colors.black),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: incrementerLike,
                      icon: Icon(Icons.thumb_up),
                      iconSize: 50,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        "${_nbreDeLikes}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: incrementerdislike,
                      icon: Icon(Icons.thumb_down),
                      iconSize: 50,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        "${_dislikeNbre}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
