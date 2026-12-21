# Scripts de configuration ERPNext

Ces scripts recréent la configuration de la clinique dans n'importe quel ERPNext (Healthcare v15).
Ils peuvent être relancés sans danger : ce qui existe déjà n'est pas recréé.

| Fichier | Rôle |
|---|---|
| `seed_clinique.py` | départements, types de RDV, Planning Standard, 4 praticiens, 5 patients, articles et prix, facturation, cabinets, champ Patient Email, notification de confirmation |
| `clinique_facture.py` | bouton **Create > Invoice** sur le rendez-vous |
| `clinique_email.py` | compte d'envoi par défaut (démonstration) |
| `clinique_api.py` | **API de l'application mobile** (voir `docs/api.md`), CORS et comptes de démonstration |
| `clinique_rdv.py` | rendez-vous de test, rapport « Appointments by Practitioner » |
| `install_docker.ps1` | installe tout dans ERPNext sous **Docker** |
| `install_wsl.sh` | même chose pour ERPNext sous **WSL** |

## Installation avec Docker

```powershell
cd C:\Users\NOM\clinique-rdv-erpnext\backend\scripts
powershell -ExecutionPolicy Bypass -File .\install_docker.ps1
```

Options : `-Container erp15-backend-1 -Site frontend`.

## Installation avec WSL

```bash
cd /mnt/c/Users/NOM/clinique-rdv-erpnext/backend/scripts
bash install_wsl.sh
```

## Comptes de démonstration (application mobile)

E-mail d'un patient (ex. `salma.bennani@example.com`). Le mot de passe est celui que vous avez défini avec :

```bash
bench --site <site> set-config clinique_demo_password '<mot de passe>'
```

## Vérification

- `/app/patient` : 5 patients — `/app/healthcare-service-unit` : 4 cabinets
- `/api/method/healthcare.clinique_api.ping` répond `ok`
- Un rendez-vous : **Create > Invoice** — `/app/email-queue` — `/app/report/Appointments by Practitioner`
