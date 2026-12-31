class Personne {
  int _id;
  String _nom;
  String _metier;
  int _telephone;
  String _imageProfil;

  Personne(
    this._id,
    this._nom,
    this._metier,
    this._telephone,
    this._imageProfil,
  );

  int get id => _id;
  set id(int value) => _id = value;

  String get nom => _nom;
  set nom(String value) {
    _nom = value;
  }

  String get metier => _metier;
  set metier(String value) {
    _metier = value;
  }

  int get telephone => _telephone;
  set telephone(int value) => _telephone = value;

  String get imageProfil => _imageProfil;
  set imageProfil(String value) {
    _imageProfil = value;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': _id,
      'nom': _nom,
      'metier': _metier,
      'telephone': _telephone,
      'imageProfil': _imageProfil,
    };
  }

  Personne.fromMap(Map<String, dynamic> map)
    : _id = map['id'],
      _nom = map['nom'],
      _metier = map['metier'],
      _telephone = map['telephone'],
      _imageProfil = map['imageProfil'];
}
