# API de l'application mobile

Base : `http://<serveur>:8000/api/method/clinique_api.api.<fonction>` (app Frappe `clinique_api`, issues #6 et #10).
Réponse : `{"message": <résultat>}`. Erreur : code HTTP 4xx/5xx avec `_server_messages`.
Authentification : en-tête `Authorization: token <api_key>:<api_secret>` (renvoyé par `login`).
Tout est réservé au patient connecté, sauf `register_patient` et `login`.

| Fonction | Méthode | Auth | Paramètres | Résultat |
|---|---|---|---|---|
| `register_patient` | POST | non | `first_name`, `last_name`, `email`, `password` (8 car. min.), `sex`, `mobile`, `dob` (facultatifs) | **201** `{message, user, patient}` |
| `login` | POST | non | `email`, `password` | `{token, full_name}` |
| `doctors` | GET | oui | | `[{id, name, department, fee}]` |
| `appointment_types` | GET | oui | | `[{name, duration}]` |
| `slots` | GET | oui | `practitioner`, `date` (AAAA-MM-JJ), `appointment_type` | `[{time "HH:MM", free, service_unit}]` |
| `book` | POST | oui | `practitioner`, `appointment_type`, `date`, `time` | **201** rendez-vous |
| `my_appointments` | GET | oui | `status`, `limit` (20, max 100), `start` (facultatifs) | `[rendez-vous]`, du plus récent au plus ancien |
| `cancel_appointment` | POST | oui | `appointment` (id) | rendez-vous mis à jour (`status` = `Cancelled`) |

Rendez-vous : `{id, doctor_name, department, appointment_type, date, time, duration, service_unit, status, invoiced, can_cancel}`.
`can_cancel` vaut `true` si le rendez-vous est à venir, non facturé et encore `Open` ou `Scheduled`.

Erreurs : 403 non connecté, 404 fiche patient ou rendez-vous introuvable (un rendez-vous d'un autre patient
renvoie aussi 404), 409 e-mail déjà utilisé **ou créneau déjà pris**, 417 données invalides ou annulation refusée
(rendez-vous passé, déjà annulé ou facturé), 429 trop de tentatives.

Règles de `slots` : Planning Standard du praticien, durée du type de rendez-vous, plages consécutives fusionnées,
rendez-vous déjà pris et heures passées aujourd'hui marqués `free: false`.
`book` revérifie le créneau côté serveur après avoir verrouillé la fiche du médecin :
deux patients ne peuvent pas obtenir le même créneau, même s'ils réservent en même temps.

Les anciennes fonctions `healthcare.clinique_api.*` (`backend/scripts/clinique_api.py` : `ping`, `login`, `doctors`,
`slots`, `book`...) ne sont plus utilisées par l'application mobile ; `ping` y reste utile pour vérifier que le serveur répond.

Captures des tests Postman : `docs/captures/postman/`.