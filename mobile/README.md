# Application mobile Clinique RDV (Flutter)

## Structure

```
lib/
  main.dart          # application et routes
  theme.dart         # couleurs et polices (maquettes)
  widgets.dart       # boutons et champs communs
  models/            # Doctor, Appointment
  services/          # ApiService (données d'exemple, API ERPNext au ticket #10)
  screens/           # connexion, inscription, accueil, médecins, cadran, mes RDV, billet
```

## Navigation

Connexion → Accueil → (Prendre rendez-vous) Médecins → Cadran du jour → Billet
Accueil → Mes rendez-vous → Billet

## Lancer

```
flutter pub get
flutter run -d chrome        # ou un émulateur Android
flutter analyze
flutter test
```
