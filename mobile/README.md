# Application mobile Clinique RDV (Flutter)

Elle utilise l'API d'ERPNext décrite dans `docs/api.md` (installée par `backend/scripts`).

## Structure

```
lib/
  main.dart          # application et routes
  theme.dart         # couleurs et polices (maquettes)
  widgets.dart       # boutons et champs communs
  models/            # Doctor, Appointment, Slot, AppointmentType
  services/          # ApiService : appels HTTP vers ERPNext
  screens/           # connexion, inscription, accueil, médecins, cadran, mes RDV, billet
```

## Lancer

1. Démarrer ERPNext (Docker) et installer les scripts : `backend/scripts/install_docker.ps1`
2. Dans `mobile/` :

```
flutter pub add http
flutter pub get
flutter run -d chrome
```

Compte de démonstration : `salma.bennani@example.com` / `Clinique2026!`

Autre adresse d'ERPNext (téléphone, émulateur Android) :

```
flutter run -d chrome --dart-define=API_URL=http://192.168.1.25:8080
```

(Émulateur Android : `http://10.0.2.2:8080`.)

## Vérifications

```
flutter analyze
flutter test
```
