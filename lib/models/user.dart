class User {
  int _id = 0;
  String _prenom = '';
  String _nom = '';
  String _adresse = '';
  String _telephone = '';
  String _sexe = '';
  String _email = '';
  String _password = '';
  User(
    this._id,
    this._prenom,
    this._nom,
    this._adresse,
    this._telephone,
    this._sexe,
    this._email,
    this._password,
  );
  User.forProfil(
    this._id,
    this._prenom,
    this._nom,
    this._adresse,
    this._telephone,
    this._email,
    this._password,
  );
  User.fromJson(
    this._id,
    this._prenom,
    this._nom,
    this._adresse,
    this._telephone,
    this._sexe,
    this._email,
    this._password,
  );
  User.fromMap(dynamic obj) {
    this._prenom = obj['prenom'];
    this._nom = obj['nom'];
    this._adresse = obj['adresse'];
    this._telephone = obj['telephone'];
    this._sexe = obj['sexe'];
    this._email = obj['email'];
    this._password = obj['password'];
    this._id = obj['id'];
  }
  int get id => _id;
  String get prenom => _prenom;
  String get nom => _nom;
  String get adresse => _adresse;
  String get sexe => _sexe;
  String get email => _email;
  String get password => _password;
  String get telephone => _telephone;
  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["id"] = _id;
    map['prenom'] = _prenom;
    map['nom'] = _nom;
    map['adresse'] = _adresse;
    map['sexe'] = _sexe;
    map["email"] = _email;
    map["password"] = _password;
    map["telephone"] = _telephone;
    return map;
  }
}
