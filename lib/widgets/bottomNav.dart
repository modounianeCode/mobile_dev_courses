import 'package:material_ui/material_ui.dart';

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  BottomNavState createState() => BottomNavState();
}

class BottomNavState extends State<BottomNav> {
  int _indexSelection = 0;

  void getSelectItem() {
    switch (_indexSelection) {
      case 0:
        print("Accueil");
        break;
      case 1:
        print("Communauté");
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
      ],
      currentIndex: _indexSelection,
      onTap: (newIndex) {
        setState(() {
          _indexSelection = newIndex;
          getSelectItem();
        });
      },
    );
  }
}
