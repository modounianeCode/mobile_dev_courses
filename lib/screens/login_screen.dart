import 'dart:convert';

import 'package:dev_mobile_courses/main.dart';
import 'package:dev_mobile_courses/models/user.dart';
import 'package:dev_mobile_courses/screens/signup_screen.dart';
import 'package:dev_mobile_courses/services/database_helper.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  LoginState createState() => LoginState();
}

class LoginState extends State<LoginScreen> {
  bool _passwordInVisible = true;
  final _formkey = GlobalKey<FormState>();
  final _emailEditController = TextEditingController();
  final _passwordEditController = TextEditingController();
  final _auth = auth.FirebaseAuth.instance;

  SharedPreferences? preferences;
  Future<void> initializePreference() async {
    this.preferences = await SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    initializePreference().whenComplete(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 80.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bienvenue !',
                      style: TextStyle(
                        fontSize: 30.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Connectez-vous pour continuer'),
                    const SizedBox(height: 50),
                    Form(
                      key: _formkey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailEditController,
                            validator: (String? value) {
                              if (value!.length == 0) {
                                return "le champs ne doit pas etre vide";
                              }
                              return null;
                            },
                            keyboardType: TextInputType.text,
                            onChanged: (value) {},
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          TextFormField(
                            controller: _passwordEditController,
                            validator: (String? value) {
                              if (value!.length == 0) {
                                return "le champs ne doit pas etre vide";
                              }
                              return null;
                            },
                            obscureText: _passwordInVisible,
                            keyboardType: TextInputType.visiblePassword,
                            onChanged: (value) {},
                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _passwordInVisible = !_passwordInVisible;
                                  });
                                },
                                icon: Icon(
                                  _passwordInVisible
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
                                child: Text(
                                  "Connexion",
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
                          const SizedBox(height: 20),
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            width: MediaQuery.of(context).size.width * 0.8,
                            height: 50,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: ElevatedButton(
                                child: Text(
                                  "Connexion au Firebase",
                                  style: TextStyle(fontSize: 14),
                                ),
                                onPressed: () {
                                  _authentificationToFirebase(context);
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
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Nouveau membre ? '),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SignUpScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Inscrivez-vous',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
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
    if (_formkey.currentState!.validate()) {
      AlertDialog alert = AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(
              backgroundColor: Colors.red,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            ),
            Container(
              margin: const EdgeInsets.only(left: 10),
              child: Text(
                "Authentification en cours...",
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Montserrat-Bold',
                  color: Colors.red,
                ),
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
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
      var email = _emailEditController.text.trim();
      var password = _passwordEditController.text.trim();
      DatabaseHelper.instance.checkUserLogin(email, password).then((result) {
        if (result != -1) {
          User user = result;
          String userEncode = jsonEncode(user.toMap());
          this.preferences!.setString('currentUser', userEncode);
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                'Authentiification réussie',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PageAccueil()),
          );
        } else {
          Navigator.of(context).pop();
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: Text('Email ou mot de passe incorect'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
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
      });
    }
  }

  _authentificationToFirebase(BuildContext context) async {
    if (_formkey.currentState!.validate()) {
      AlertDialog alert = AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(
              backgroundColor: Colors.red,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            ),
            Container(
              margin: const EdgeInsets.only(left: 10),
              child: Text(
                "Authentification en cours...",
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Montserrat-Bold',
                  color: Colors.red,
                ),
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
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
      var email = _emailEditController.text.trim();
      var password = _passwordEditController.text.trim();

      try {
        final user = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        if (user != null) {
          if (!mounted) return;
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                'Authentiification réussie',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PageAccueil()),
          );
        }
      } catch (e) {
        if (!mounted) return;
        Navigator.of(context).pop();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text('Email ou mot de passe incorect'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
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
        print(e);
      }
    }
  }
}
