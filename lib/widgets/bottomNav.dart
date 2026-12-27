import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/main.dart';
import 'package:dev_mobile_courses/screens/communaute_screen.dart';
import 'package:dev_mobile_courses/screens/countries_screen.dart';

class BottomNav extends StatefulWidget {
  int indexSelection;

  BottomNav({super.key, required this.indexSelection});

  BottomNavState createState() => BottomNavState();
}

class BottomNavState extends State<BottomNav> {
  void getSelectItem() {
    switch (widget.indexSelection) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PageAccueil()),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PageCommunaute()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CountriesScreen()),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Colors.red,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.white,
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Communauté"),
        BottomNavigationBarItem(icon: Icon(Icons.flag),label: "Pays")
      ],
      currentIndex: widget.indexSelection,
      onTap: (newIndex) {
        setState(() {
          widget.indexSelection = newIndex;
          getSelectItem();
        });
      },
    );
  }
}
