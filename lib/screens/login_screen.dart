import 'package:material_ui/material_ui.dart';
import 'package:dev_mobile_courses/main.dart';

class LoginScreen extends StatefulWidget {
  LoginState createState() => LoginState();
}

class LoginState extends State<LoginScreen> {
  bool _passwordInvisible = true;
  final _formKey = GlobalKey<FormState>();
  final _emailEditController = TextEditingController();
  final _passwordEditController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Bienvenue !",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text("Connectez vous pour continuer"),
                    const SizedBox(height: 50),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailEditController,
                            validator: (String? value) {
                              if (value!.length == 0) {
                                return "Le champ ne doit pas etre vide";
                              }
                              return null;
                            },
                            keyboardType: TextInputType.text,
                            onChanged: (value) {},
                            decoration: const InputDecoration(
                              labelText: "E-mail",
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _passwordEditController,
                            validator: (String? value) {
                              if (value!.length == 0) {
                                return "Le champ ne doit pas etre vide";
                              }
                              return null;
                            },
                            obscureText: _passwordInvisible,
                            keyboardType: TextInputType.visiblePassword,
                            onChanged: (value) {},
                            decoration: InputDecoration(
                              labelText: "Mot de passe",
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _passwordInvisible = !_passwordInvisible;
                                  });
                                },
                                icon: Icon(
                                  _passwordInvisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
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
                                child: Text(
                                  "Connexion",
                                  style: TextStyle(fontSize: 14),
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
            ],
          ),
        ),
      ),
    );
  }

  _handleSubmit(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      var email = _emailEditController.text.trim();
      var password = _passwordEditController.text.trim();

      if (email == "modou@gmail.com" && password == "1234") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              "Authentification réussie",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: ((context) => PageAccueil())),
        );
      } else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text('Email ou mot de passe incorrect'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    "OK",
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
    }
  }
}
