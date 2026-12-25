import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/widgets/bottomNav.dart';

class PageCommunaute extends StatefulWidget {
  PageCommunauteState createState() => PageCommunauteState();
}

class PageCommunauteState extends State<PageCommunaute> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: Center(
        child: Text(
          "Bonjour Page Communauté",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
