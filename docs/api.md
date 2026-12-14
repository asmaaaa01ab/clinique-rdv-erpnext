# API de l'application mobile

Base : `http://<serveur>:8080/api/method/healthcare.clinique_api.<fonction>`
Réponse : `{"message": <résultat>}`. Erreur : code HTTP 4xx/5xx avec `_server_messages`.
Authentification : en-tête `Authorization: token <api_key>:<api_secret>` (fourni par `login` / `register_patient`).

| Fonction | Méthode | Auth | Paramètres | Résultat |
|---|---|---|---|---|
| `ping` | GET | non | | `"ok"` |
| `login` | POST | non | `email`, `password` | `{token, full_name}` |
| `register_patient` | POST | non | `first_name`, `last_name`, `email`, `mobile`, `password` | `{token, full_name}` |
| `doctors` | GET | oui | | `[{id, name, department, fee}]` |
| `appointment_types` | GET | oui | | `[{name, duration}]` |
| `slots` | GET | oui | `practitioner`, `date` (AAAA-MM-JJ), `appointment_type` | `[{time "HH:MM", free, service_unit}]` |
| `book` | POST | oui | `practitioner`, `appointment_type`, `date`, `time` | rendez-vous (voir ci-dessous) |
| `my_appointments` | GET | oui | | `[rendez-vous]` |

Rendez-vous : `{id, doctor_name, department, appointment_type, date, time, service_unit, status, invoiced}`.

La prise de rendez-vous déclenche la notification e-mail (Email Queue) comme dans ERPNext.
`slots` utilise le Planning Standard du praticien, la durée du type de rendez-vous et les rendez-vous déjà pris.
