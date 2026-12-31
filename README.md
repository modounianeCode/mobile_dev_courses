# dev_mobile_courses

Application Flutter réalisée dans le cadre du TP guidé **TP07 – Widgets de base** (support PDF `TP07_dev_mobile_Final.pdf`).

Elle regroupe :
- une page d'accueil avec compteurs Like / Dislike ;
- une page Communauté avec CRUD local (SQLite) et photo (galerie / appareil photo) ;
- une liste de pays récupérée depuis une API REST, enrichie avec la **World Bank** pour la population et la superficie (drapeaux SVG + fiche détail) ;
- un menu latéral (Drawer) avec profil, service client et déconnexion ;
- une inscription / connexion locale (SQLite + SharedPreferences) ;
- une inscription / connexion cloud avec **Firebase Authentication**.

---

## 1. Prérequis

- **Flutter** (SDK Dart `^3.14.0`, projet créé avec Flutter 3.50.1)
- **Android Studio** / un émulateur Android ou un téléphone, **ou** Chrome pour le web
- **Node.js** et **Firebase CLI** (`npm install -g firebase-tools`) pour la configuration Firebase
- **FlutterFire CLI** (`dart pub global activate flutterfire_cli`)
- Une connexion Internet (API pays, images réseau, Firebase)

Installation des dépendances :

```bash
flutter pub get
```

Lancement :

```bash
flutter run
```

Build web (vérifié) :

```bash
flutter build web --no-tree-shake-icons
```

---

## 2. Arborescence du projet

```
dev_mobile_courses/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── models/
│   │   ├── country.dart
│   │   ├── personne.dart
│   │   └── user.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── communaute_screen.dart
│   │   ├── countries_screen.dart
│   │   ├── country_detail_screen.dart
│   │   └── profil_screen.dart
│   ├── services/
│   │   ├── backend_service.dart
│   │   └── database_helper.dart
│   └── widgets/
│       ├── alertMessage.dart
│       ├── bottomNav.dart
│       └── menuDrawer.dart
├── assets/
│   └── images/
│       └── modou.jpg
├── android/
│   └── app/
│       └── google-services.json
├── ios/ · web/ · linux/ · macos/ · windows/
├── firebase.json
├── pubspec.yaml
├── analysis_options.yaml
└── TP07_dev_mobile_Final.pdf
```

---

## 3. Explication fichier par fichier

### 3.1 `lib/main.dart`

Point d'entrée de l'application.

- `main()` est désormais **asynchrone** :
  ```dart
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
  ```
  → initialise Firebase (Android, iOS, Web) avant de lancer l'application.
- `MyApp` (`StatelessWidget`) : retourne le `MaterialApp` global avec :
  - `debugShowCheckedModeBanner: false` (supprime le bandeau DEBUG) ;
  - `home: LoginScreen()` : l'écran de connexion est la première page affichée.
- `PageAccueil` (`StatefulWidget`) : page d'accueil atteinte après connexion.
  - Contient un `Scaffold` avec `AppBar` rouge « Page Accueil », le `MenuDrawer` et le `BottomNav` (index 0).
  - Corps scrollable : image `assets/images/modou.jpg`, texte descriptif, et deux `Column` avec `IconButton` pouce levé / baissé.
  - Variables d'état `_nbreDeLikes` et `_dislikeNbre`, incrémentées via `setState` dans `incrementerLike()` / `incrementerdislike()`.

### 3.2 `lib/firebase_options.dart` *(généré)*

Fichier généré automatiquement par `flutterfire configure`.

- Contient la classe `DefaultFirebaseOptions` avec les configurations **Web**, **Android** et **iOS** du projet Firebase `mobilecourse-22e05` :
  - `apiKey`, `appId`, `messagingSenderId`, `projectId`, `storageBucket`, `authDomain` / `iosClientId`.
- Utilisé dans `main.dart` via `DefaultFirebaseOptions.currentPlatform`.
- ⚠️ Ne pas modifier à la main : régénérer avec `flutterfire configure` si besoin.
- ℹ️ **Pas de `databaseURL` ici** : l'application utilise uniquement **Firebase Authentication**. La Realtime Database (`https://mobilecourse-22e05-default-rtdb.firebaseio.com/`) n'est pas utilisée par le code actuel.

### 3.3 `lib/models/`

#### `country.dart`
Modèle `Country` pour un pays de l'API :
- champs : `name`, `capital`, `population` (`double`), `area` (`double`), `flagUrl` (`String`) ;
- constructeur nommé avec paramètres `required`.

#### `personne.dart`
Modèle `Personne` pour la page Communauté :
- champs privés : `_id`, `_nom`, `_metier`, `_telephone`, `_imageProfil` ;
- getters/setters pour chaque champ ;
- `toMap()` : conversion en `Map<String, dynamic>` pour l'insertion SQLite ;
- `Personne.fromMap(Map<String, dynamic>)` : reconstruction depuis une ligne SQLite.

#### `user.dart`
Modèle `User` pour l'inscription / connexion :
- champs privés : `_id`, `_prenom`, `_nom`, `_adresse`, `_telephone`, `_sexe`, `_email`, `_password` ;
- constructeurs :
  - `User(...)` : constructeur complet ;
  - `User.forProfil(...)` : sans le sexe ;
  - `User.fromJson(...)` : constructeur positionnel ;
  - `User.fromMap(dynamic obj)` : depuis un résultat SQLite ;
- getters pour tous les champs ;
- `toMap()` : conversion en `Map` pour SQLite et pour la sérialisation JSON dans `SharedPreferences` (`jsonEncode(user.toMap())`).

### 3.4 `lib/services/`

#### `database_helper.dart`
Singleton d'accès à la base **SQLite** (`mydb.db`, version 1).

- `DatabaseHelper.instance` : instance unique (`_privateConstructor`).
- `database` : ouvre la base à la demande via `_initDatabase()` (répertoire documents + `sqflite.openDatabase`).
- `_onCreate(...)` : crée les tables :
  - **`users`** : `id`, `prenom`, `nom`, `adresse`, `telephone`, `sexe`, `email`, `password` ;
  - **`personne`** : `id` (auto-incrément), `nom`, `metier`, `telephone`, `imageProfil`.
- `_onUpgrade(...)` : prévue pour les migrations (`PRAGMA user_version`).
- Méthodes CRUD :
  - `insertPersonne(Personne)` : refuse les doublons sur le nom (`-1`) puis `insert` ;
  - `getAllPersonnes()` : renvoie `List<Personne>` ou `-1` si vide ;
  - `deletePersonne(int id)` : suppression par id ;
  - `insertUser(User)` : refuse un e-mail déjà présent (`-1`) puis `insert` ;
  - `checkUserLogin(email, password)` : renvoie l'utilisateur trouvé ou `-1` ;
  - `checkUserEmail(email)`, `checkUserTelephone(telephone)`, `checkUserLoginTelephone(telephone, password)` : vérifications complémentaires ;
  - `getUser(int id)` : récupère un utilisateur par id ;
  - `isDatabaseExists(path)` : vérifie l'existence de la base.

#### `backend_service.dart`
Service de récupération des pays. Il combine **deux sources de données** :

1. **Countries Now** pour les informations de base :
   - URL : `https://countriesnow.space/api/v0.1/countries/info?returns=population,area,flag,iso2,iso3,phone_code,capital`.
   - Fournit le nom, la capitale, le drapeau et les codes ISO (`iso2`, `iso3`).
   - ⚠️ Cette API ne renvoie en réalité **ni `population` ni `area`**, et certains territoires n'ont **pas de champ `flag`**.

2. **World Bank** pour les chiffres :
   - population : `https://api.worldbank.org/v2/country/all/indicator/SP.POP.TOTL?format=json&per_page=400&mrnev=1` ;
   - superficie : `https://api.worldbank.org/v2/country/all/indicator/AG.SRF.TOTL.K2?format=json&per_page=400&mrnev=1` ;
   - les résultats sont indexés par code ISO3 (`SEN`, `FRA`, …) puis associés au pays correspondant.

Fonctionnement de `static Future<dynamic> getCountries()` :

- lance les **trois requêtes en parallèle** avec `Future.wait` ;
- timeout de 30 s pour Countries Now et 20 s pour la World Bank ;
- vérifie `statusCode == 200` puis `body['error'] == true` pour Countries Now ;
- pour le drapeau :
  - utilise `item['flag']` s'il existe ;
  - sinon construit une URL de secours avec `flagcdn.com` à partir de `iso2` ;
  - sinon met une chaîne vide (l'écran affiche alors une icône de drapeau) ;
- récupère la population et la superficie via le code ISO3 ;
  - si la World Bank ne fournit pas la donnée, la valeur reste `0.0` et l'interface affiche `N/A` ;
- trie la liste par nom (`compareTo`) ;
- retourne la liste des pays, ou **`-1`** en cas d'erreur (exception loguée).

En résumé :

```
Countries Now ──► nom, capitale, drapeau, iso2/iso3
World Bank   ──► population, superficie (via iso3)
                    │
                    ▼
             List<Country> triée par nom
```

### 3.5 `lib/screens/`

#### `login_screen.dart`
Écran de connexion (page initiale de l'application).

- Champs : e-mail, mot de passe (avec icône œil pour afficher/masquer via `_passwordInVisible`), `Form` validé par `_formkey`.
- `initState()` initialise `SharedPreferences`.
- Bouton **« Connexion »** → `_handleSubmit(context)` :
  - affiche un dialogue de chargement ;
  - appelle `DatabaseHelper.instance.checkUserLogin(email, password)` ;
  - si succès : encode l'utilisateur en JSON (`user.toMap()`), le stocke dans `SharedPreferences` sous la clé **`currentUser`**, affiche un `SnackBar` vert, puis navigue vers `PageAccueil` ;
  - sinon : affiche `AlertDialog` « Email ou mot de passe incorect ».
- Bouton **« Connexion au Firebase »** → `_authentificationToFirebase(context)` :
  - affiche le dialogue de chargement ;
  - appelle `FirebaseAuth.instance.signInWithEmailAndPassword(email, password)` ;
  - si succès : `SnackBar` vert + navigation vers `PageAccueil` ;
  - si échec : `AlertDialog` affichant **la vraie erreur Firebase** (`Erreur Firebase : ...`), par exemple `wrong-password`, `user-not-found`, `operation-not-allowed`, `network-request-failed`. Cela permet de diagnostiquer précisément le problème au lieu d'un message générique.
- Lien **« Inscrivez-vous »** → navigation vers `SignUpScreen`.

> ⚠️ **Deux systèmes de connexion différents**
>
> - **« Connexion »** vérifie la base **SQLite locale** de l'appareil (`mydb.db`).
> - **« Connexion au Firebase »** vérifie un compte dans **Firebase Authentication** (console Firebase → *Authentication → Users*).
>
> Un compte créé uniquement dans SQLite ne fonctionne pas avec le bouton Firebase, et inversement. Un compte visible dans **Realtime Database** n'est pas non plus un compte d'authentification.

#### `signup_screen.dart`
Écran d'inscription (formulaire complet).

- Champs : prénom, nom, adresse, sexe (`DropdownButtonFormField` : Masculin / Féminin), téléphone, e-mail, mot de passe (visible/masqué).
- Validations :
  - champs non vides ;
  - `isEmail()` : regex e-mail ;
  - `isPhone()` : regex `^[0-9]{9}$` (9 chiffres) ;
  - sexe obligatoire.
- `_handleSubmit(context)` :
  1. valide le formulaire et affiche un dialogue « Inscription en cours... » ;
  2. crée un `User` et l'enregistre en **SQLite** via `DatabaseHelper.instance.insertUser(user)` ;
  3. crée le compte **Firebase** avec `FirebaseAuth.instance.createUserWithEmailAndPassword(...)` ;
  4. en cas de succès : ferme le chargement, affiche « Enregistrement effectué avec success », puis redirige vers `LoginScreen` ;
  5. en cas d'erreur Firebase : affiche un dialogue « Erreur Firebase : ... ».
- ⚠️ L'enregistrement SQLite est fait **avant** Firebase : si la création Firebase échoue (mot de passe de moins de 6 caractères, e-mail déjà utilisé, fournisseur E-mail/Mot de passe désactivé, réseau…), le compte local reste créé mais le compte Firebase n'existe pas. Il faut alors utiliser « Connexion » ou corriger l'erreur Firebase puis recréer le compte.
- Lien **« Connectez-vous »** → retour à `LoginScreen`.

#### `communaute_screen.dart`
Page Communauté : liste des personnes stockées en SQLite.

- `initState()` → `getPersonnes()` charge les données via `DatabaseHelper.instance.getAllPersonnes()`.
- Si la liste est vide : message centré « Aucune personne n'est ajouté pour l'instant ».
- Sinon `builListView()` : `ListView.separated` avec `Divider` rouge.
- `getLisTile(index, context, item)` : `ListTile` avec :
  - avatar (`CircleAvatar`) : `AssetImage` si le chemin commence par `assets/`, sinon `FileImage` ;
  - nom, métier + téléphone ;
  - icône supprimer → `deletePersonne`, retrait de la liste et `SnackBar` ;
  - `onTap` → `showDialog` avec `getAlertDialogInfosPersonne`.
- `getAlertDialogInfosPersonne(...)` / `getAlerDialogsDetailInfos(...)` : boîte de dialogue rouge affichant photo, nom, métier, téléphone.
- `FloatingActionButton` (+) → `addPersonne()` :
  - `AlertDialog` avec sélection de photo (`ImagePicker`, galerie ou appareil photo via `_showSelectionDialog()` / `selectOrTakePhoto()`), champs nom complet, métier, téléphone et bouton « Enregistrer » ;
  - `_handleSubmit(context)` valide, insère `Personne(Random().nextInt(100), ..., imagePhath)` dans SQLite, ferme le dialogue et affiche le message de succès puis recharge la page.

#### `countries_screen.dart`
Page « Les pays du monde ».

- `initState()` → `getCountries()` appelle `BackendService.getCountries()` :
  - si `-1` : affiche `showMessageDialog` d'erreur API **sans quitter la page** ;
  - sinon remplit `countries` via `setState`.
- `build` : `AppBar` rouge, `MenuDrawer`, `BottomNav(indexSelection: 2)`, et :
  - `_showProgress()` tant que la liste est vide (indicateur de chargement + « Chargement... ») ;
  - `_showCountries(countries)` : `ListView.builder` de `Card` / `ListTile` avec :
    - drapeau SVG (`SvgPicture.network`) et indicateur de chargement ;
    - icône `Icons.flag` si l'URL du drapeau est vide ;
    - nom, capitale, population formatée sans décimale (`N/A` si la donnée est absente) ;
  - `onTap` → navigation vers `CountryDetailScreen(country: ...)`.

#### `country_detail_screen.dart`
Fiche détail d'un pays (`StatelessWidget`).

- `AppBar` rouge avec le nom du pays.
- Drapeau en grand via `SvgPicture.network(country.flagUrl, fit: BoxFit.cover)`.
- `Card` avec les informations : **Capital**, **Population**, **Surface** :
  - population affichée sans décimale, ou `N/A` si `0` ;
  - surface affichée en `km²`, ou `N/A` si `0`.

#### `profil_screen.dart`
Page Profil de l'utilisateur connecté.

- `Uint8List? _imageBytes` (image en mémoire) et `ImagePicker picker`.
- `initState()` initialise `SharedPreferences` puis `placeImage()` :
  - relit l'image encodée en base64 stockée sous la clé **`profilImageData`** et l'affiche avec `Image.memory` ;
  - compatibilité avec l'ancien système : si `profilImageData` est absent, lit l'ancien chemin `profilImage` (sur mobile uniquement) et charge le fichier en mémoire.
- Photo de profil dans un `Stack`/`ClipOval` (placeholder `assets/images/modou.jpg`) avec bouton caméra ouvrant `_showSelectionDialog()` (Galerie / Appareil photo) → `selectOrTakePhoto(ImageSource)` :
  - redimensionne l'image (`maxWidth: 1024`, `maxHeight: 1024`, `imageQuality: 85`) pour éviter les crashes mémoire avec les photos trop lourdes ;
  - lit les octets via `pickedFile.readAsBytes()` puis les stocke en base64 dans `SharedPreferences` (`profilImageData`) ;
  - met à jour l'affichage via `setState` uniquement si l'écran est encore monté (`mounted`) ;
  - en cas d'erreur, affiche un `SnackBar` au lieu de laisser l'application planter.
- Deux `ListTile` :
  - **Mon compte** → `_showDialog(context)` : décode `currentUser` depuis `SharedPreferences` et affiche prénom + nom + sexe, adresse, téléphone, e-mail dans un `AlertDialog` ;
  - **Déconnexion** → `pushAndRemoveUntil` vers `LoginScreen`.
- Méthode `_makingPhoneCall()` (utilitaire `url_launcher`, non appelée actuellement).

### 3.6 `lib/widgets/`

#### `alertMessage.dart`
Fonction globale `showMessageDialog(context, titleMessage, errorMessage)` :
- affiche un `AlertDialog` avec un titre, un message et un bouton « OUI » qui ferme la boîte.

#### `bottomNav.dart`
Widget `BottomNav` (`StatefulWidget`) de navigation inférieure.

- Reçoit `indexSelection` (0 = Accueil, 1 = Communauté, 2 = Pays).
- `getSelectItem()` redirige via `Navigator.push` vers `PageAccueil`, `PageCommunaute` ou `CountriesScreen`.
- `BottomNavigationBar` rouge avec items : Accueil (`Icons.home`), Communauté (`Icons.person`), Pays (`Icons.flag`).

#### `menuDrawer.dart`
Menu latéral (`StatefulWidget`).

- `initState()` initialise `SharedPreferences` puis `recupeDataInPreferences()` :
  - lit `profilImageData` (base64) et charge l'image dans `_imageBytes` via `MemoryImage` ; fallback sur l'ancien chemin `profilImage` sur mobile si besoin ;
  - lit `currentUser` (JSON) et le décode dans `user`.
- En-tête personnalisé en dégradé blanc/rouge (`SafeArea` + `Container` flexible avec `Column(mainAxisSize: MainAxisSize.min)`) : avatar (photo ou `assets/images/modou.jpg`), nom/prénom et e-mail de l'utilisateur connecté.
  - L'ancien `DrawerHeader` avait une hauteur fixe de 160 px : l'ajout du nom et de l'e-mail de l'utilisateur connecté provoquait un débordement (`bottom overflowed by 11 pixels`). L'en-tête s'adapte maintenant à son contenu.
- Options : **Accueil**, **Communauté**, **Profil**, **Service Client** (`appeler()` via `url_launcher` vers `+221 70 420 15 35`), **Quitter** (`exit(0)`).

### 3.7 `assets/images/modou.jpg`
Image de profil / illustration utilisée sur la page d'accueil, dans le Drawer et comme placeholder du profil.
Déclarée dans `pubspec.yaml` :
```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

---

## 4. Dépendances et configuration (`pubspec.yaml`)

| Dépendance | Rôle dans le projet |
|---|---|
| `material_ui` | Widgets Material utilisés dans les fichiers (`package:material_ui/material_ui.dart`) |
| `cupertino_icons` | Icônes Cupertino |
| `url_launcher` | Appel téléphonique du service client (`tel:...`) |
| `http` | Requêtes HTTP vers l'API des pays |
| `connectivity_plus` | Vérification de l'état de connexion (installé, prévu pour le TP) |
| `flutter_svg` | Affichage des drapeaux SVG de l'API |
| `shared_preferences` | Stockage local `currentUser`, `profilImageData` (image de profil en base64) et ancien `profilImage` |
| `image_picker` | Choix d'une photo dans la galerie ou prise avec l'appareil photo |
| `sqflite` | Base de données SQLite locale (`mydb.db`) |
| `path_provider` / `path` | Chemin de la base de données et chemins de fichiers |
| `firebase_core` | Initialisation Firebase dans `main.dart` |
| `firebase_auth` | Inscription / connexion par e-mail et mot de passe |

Dépendances de dev : `flutter_test`, `flutter_lints`.

---

## 5. Configurations Firebase effectuées

Projet Firebase utilisé : **`mobilecourse-22e05`**.

### Commandes exécutées
```bash
flutter pub add firebase_core firebase_auth
flutterfire configure --project=mobilecourse-22e05 --platforms=android,ios,web --yes
```

### Éléments générés / modifiés
- **`lib/firebase_options.dart`** : options Firebase pour **Web**, **Android** et **iOS** (`DefaultFirebaseOptions.currentPlatform`).
- **`android/app/google-services.json`** : fichier de configuration Google Services pour l'application Android `com.example.dev_mobile_courses`.
- **`android/settings.gradle.kts`** : ajout du plugin Google Services dans le bloc `plugins` :
  ```kotlin
  id("com.google.gms.google-services") version("4.4.4") apply false
  ```
- **`android/app/build.gradle.kts`** : application du plugin `com.google.gms.google-services`.
- **`firebase.json`** : mémorise la configuration FlutterFire (projectId, appId Android, chemins de sortie `google-services.json` et `firebase_options.dart`).
- **`lib/main.dart`** : initialisation Firebase :
  ```dart
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  ```
- **Firebase Console** : fournisseur **E-mail/Mot de passe** activé dans *Authentication → Sign-in method*.

### Fonctionnement de l'authentification
- **Inscription** (`signup_screen.dart`) : enregistrement local SQLite **puis** création du compte Firebase.
- **Connexion locale** (`login_screen.dart` → « Connexion ») : vérifie SQLite et stocke l'utilisateur dans `SharedPreferences` (`currentUser`).
- **Connexion cloud** (`login_screen.dart` → « Connexion au Firebase ») : `signInWithEmailAndPassword` via Firebase Auth ; en cas d'échec, le message affiche l'erreur Firebase réelle pour faciliter le diagnostic.
- Les codes d'accès sont préfixés `import 'package:firebase_auth/firebase_auth.dart' as auth;` pour éviter le conflit entre la classe `User` locale et `User` de Firebase.
- **Realtime Database** : l'URL `https://mobilecourse-22e05-default-rtdb.firebaseio.com/` n'est **pas utilisée** par l'application (pas de dépendance `firebase_database` et pas de `databaseURL`). Les comptes de connexion sont stockés dans **Firebase Authentication**, pas dans la Realtime Database.

---

## 6. Configuration des autres plateformes

- **Android** : `namespace` et `applicationId` = `com.example.dev_mobile_courses` (voir `android/app/build.gradle.kts`) ; plugin Google Services appliqué ; `google-services.json` présent.
- **Web** : aucune configuration supplémentaire (les options sont dans `lib/firebase_options.dart`).
- **iOS** : le bundle id enregistré est `com.example.devMobileCourses` ; les options sont dans `firebase_options.dart` (aucun `GoogleService-Info.plist` n'a été généré). Les clés `NSCameraUsageDescription` et `NSPhotoLibraryUsageDescription` sont présentes dans `ios/Runner/Info.plist` pour autoriser `image_picker`.
- Les dossiers `linux/`, `macos/`, `windows/` n'ont pas été configurés pour Firebase (`DefaultFirebaseOptions` lève `UnsupportedError` sur ces plateformes).

---

## 7. Flux de navigation

```
LoginScreen
 ├── « Inscrivez-vous » ──► SignUpScreen ──► (succès) ──► LoginScreen
 ├── « Connexion » (SQLite + SharedPreferences) ──► PageAccueil
 └── « Connexion au Firebase » ──► PageAccueil

PageAccueil / PageCommunaute / CountriesScreen
 ├── BottomNav (Accueil │ Communauté │ Pays)
 └── MenuDrawer
      ├── Accueil ──► PageAccueil
      ├── Communauté ──► PageCommunaute
      ├── Profil ──► ProfilScreen
      ├── Service Client ──► appel téléphonique
      └── Quitter ──► exit(0)

CountriesScreen ──► CountryDetailScreen
```

---

## 8. Points de vigilance / limites connues

- Les mots de passe sont stockés **en clair** dans SQLite (`users.password`) : à remplacer par un hash en production.
- Les requêtes SQLite utilisent de la concaténation de chaînes ; préférer les paramètres liés (`whereArgs`) pour éviter les injections SQL.
- L'identifiant d'une `Personne` ajoutée est généré avec `Random().nextInt(100)` : risque de collision si beaucoup de personnes.
- `flutter analyze` ne remonte aucune erreur, mais des avertissements de style (méthodes inutilisées `_makingPhoneCall`, `_onUpgrade`, `print` dans le code du TP, `must_be_immutable` sur `BottomNav`).
- La configuration Firebase des plateformes desktop (Linux/macOS/Windows) n'est pas faite.
- La partie « appel téléphonique » et `image_picker` nécessitent un vrai appareil ou émulateur pour un test complet.
- L'API Countries Now ne fournit pas `population` ni `area` : ces données viennent de la World Bank. Environ 215 pays sur 250 ont une population/superficie ; les petits territoires non couverts affichent `N/A`.
- Certains drapeaux de Countries Now sont absents : un drapeau de secours est construit via `flagcdn.com` à partir du code `iso2`, sinon une icône est affichée.

---

## 9. Comprendre et dépanner (FAQ)

### 9.1 « Je crée un compte mais je n'arrive pas à me connecter »
Il faut savoir **quel bouton** est utilisé :

| Bouton | Compte vérifié | Où le vérifier |
|---|---|---|
| **Connexion** | SQLite locale (`mydb.db`) | même appareil / même installation |
| **Connexion au Firebase** | Firebase Authentication | Firebase Console → **Authentication → Users** |

Cas fréquents :

- Compte créé via **Inscrivez-vous** puis tentative avec **Connexion au Firebase** : si Firebase a refusé la création (mot de passe < 6 caractères, e-mail déjà utilisé, fournisseur désactivé, réseau), le compte existe seulement en SQLite. Vérifier le message affiché à l'inscription et la présence de l'utilisateur dans **Authentication → Users**.
- Compte créé dans **Realtime Database** : ce n'est pas un compte Firebase Authentication, donc la connexion Firebase ne le trouve pas.
- Compte créé sur un autre appareil / après réinstallation : la base SQLite locale ne le contient plus.

### 9.2 « Pourquoi les pays ne s'affichent pas ? »
Avant correction, l'API renvoyait 28 pays sans champ `flag` (`null`), ce qui provoquait une erreur lors de la création des objets `Country` et faisait échouer toute la liste (`getCountries()` renvoyait `-1`).

Maintenant :

- un drapeau de secours est généré via `flagcdn.com` avec le code `iso2` ;
- si aucun drapeau n'est disponible, une icône `Icons.flag` est affichée ;
- la population et la superficie sont récupérées depuis la World Bank ;
- les valeurs manquantes s'affichent en `N/A` ;
- en cas d'erreur API, un dialogue explique le problème sans fermer l'écran.

### 9.3 « Le menu Drawer affiche bottom overflowed by 11 pixels »
Ce problème apparaissait après connexion : le nom et l'e-mail s'ajoutaient sous l'avatar dans un `DrawerHeader` de hauteur fixe (160 px), ce qui dépassait de quelques pixels. L'en-tête du Drawer est maintenant un `Container` flexible dans un `SafeArea`, avec une `Column` en `MainAxisSize.min` : il grandit automatiquement selon le contenu et ne déborde plus.

### 9.4 « L'application saute quand je change ma photo de profil »
Plusieurs causes possibles ont été corrigées :

- **Photos trop lourdes / mémoire insuffisante** : l'image est maintenant redimensionnée à 1024×1024 et compressée à 85 % avant utilisation.
- **Image stockée comme chemin de cache** : `Image.file` dépendait d'un fichier temporaire qui pouvait être supprimé ou inaccessible. L'image est désormais stockée en base64 dans `SharedPreferences` (`profilImageData`) et affichée avec `Image.memory`, ce qui fonctionne aussi sur le web.
- **`setState` après fermeture de l'écran** : les appels sont maintenant protégés par `if (!mounted) return;`.
- **Erreur de sélection** : les exceptions sont interceptées et affichées dans un `SnackBar`.
- **iOS** : ajout des clés `NSCameraUsageDescription` et `NSPhotoLibraryUsageDescription` dans `ios/Runner/Info.plist` (obligatoires pour `image_picker`).
- Le dialogue de sélection est fermé **avant** l'ouverture de la galerie / du caméra.

Si le problème persiste, lancer `flutter run` et copier le message d'erreur affiché dans la console.

### 9.5 Où voir les logs utiles ?
Lancer l'application dans le terminal (`flutter run`) et regarder la console :

- `Récupération des données des pays`
- `HTTP: 200`
- `Pays récupérés: 250`
- `Erreur BackendService: ...` en cas de problème réseau/API
- `Erreur World Bank: ...` si les données World Bank ne répondent pas (les pays s'affichent quand même avec `N/A`).
