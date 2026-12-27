import 'package:material_ui/material_ui.dart';

void showMessageDialog(
  BuildContext context,
  String titleMessage,
  String errorMessage,
) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(titleMessage),
        content: SingleChildScrollView(
          child: ListBody(children: [Text(errorMessage)]),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text("OUI"),
          ),
        ],
      );
    },
  );
}
