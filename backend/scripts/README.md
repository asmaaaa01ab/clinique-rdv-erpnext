# Scripts de configuration ERPNext (issue #5)

Ces scripts recréent la configuration de la clinique dans n'importe quel ERPNext (Healthcare v15).
Ils peuvent être relancés sans danger : ce qui existe déjà n'est pas recréé.

| Fichier | Rôle |
|---|---|
| `seed_clinique.py` | départements, types de RDV, Planning Standard, 4 praticiens, 5 patients, articles et prix, facturation (Healthcare Settings), cabinets, champ Patient Email, notification de confirmation |
| `clinique_facture.py` | bouton **Create > Invoice** sur le rendez-vous |
| `clinique_email.py` | compte d'envoi par défaut (démonstration) |
| `clinique_rdv.py` | rendez-vous de test, rapport « Appointments by Practitioner », vérification de l'Email Queue |
| `install_docker.ps1` | installe tout dans ERPNext sous **Docker** (détecte le conteneur et le site) |
| `install_wsl.sh` | même chose pour ERPNext sous **WSL** |

## Installation avec Docker (PowerShell, ERPNext démarré)

```powershell
cd C:\Users\NOM\clinique-rdv-erpnext
git pull
cd backend\scripts
powershell -ExecutionPolicy Bypass -File .\install_docker.ps1
```

Si la détection échoue : `.\install_docker.ps1 -Container erp15-backend-1 -Site frontend`
(noms visibles avec `docker ps` et `docker exec NOM_CONTENEUR ls /home/frappe/frappe-bench/sites`).

## Installation avec WSL

```bash
cd /mnt/c/Users/NOM/clinique-rdv-erpnext/backend/scripts
bash install_wsl.sh
```

## Vérification

- `/app/patient` : 5 patients — `/app/healthcare-service-unit` : 4 cabinets
- Un rendez-vous : **Create > Invoice** génère la facture
- `/app/email-queue` : e-mails de confirmation — `/app/report/Appointments by Practitioner`

Les sorties doivent afficher `OK` ; si une ligne affiche `ERROR`, copier le message.
