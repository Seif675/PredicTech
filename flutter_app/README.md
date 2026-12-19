# PredicTech – Application Flutter

Application de supervision : jauge de courant en temps réel, historique, alertes, chat d'équipe, paramètres et espace administrateur.

## Lancer

1. Renseigner les identifiants HiveMQ dans `lib/core/providers/sensor_provider.dart` (`_broker`, `_user`, `_pass`).
2. Remplacer `YOUR_ADMIN_PASSWORD` dans `lib/core/providers/auth_provider.dart`.
3. `flutter pub get`, puis `flutter run` (ou `flutter build apk --release`).

Firebase (Authentication + Realtime Database) est configuré dans `lib/main.dart` et `android/app/google-services.json` ; pour utiliser un autre projet Firebase, remplacer ces valeurs.
