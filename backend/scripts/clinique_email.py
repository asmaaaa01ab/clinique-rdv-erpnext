"""Compte d'envoi par défaut pour la démonstration (issue #5).
Install: bench --site frontend execute healthcare.clinique_email.installer
Les e-mails sont mis dans l'Email Queue ; aucun serveur SMTP réel n'est utilisé."""
import frappe


def installer():
    nom = "Clinique Noor"
    if frappe.db.exists("Email Account", nom):
        print("OK  Email Account already exists")
        return
    d = frappe.get_doc({
        "doctype": "Email Account",
        "email_account_name": nom,
        "email_id": "clinique.noor@example.com",
        "password": frappe.generate_hash(length=20),
        "enable_outgoing": 1,
        "default_outgoing": 1,
        "smtp_server": "localhost",
        "smtp_port": 1025,
        "use_tls": 0,
        "use_ssl_for_outgoing": 0,
        "always_use_account_email_id_as_sender": 1,
        "awaiting_password": 0,
    })
    d.flags.ignore_validate = True  # pas de test de connexion SMTP
    d.insert(ignore_permissions=True, ignore_mandatory=True)
    frappe.db.commit()
    print("OK  Default outgoing Email Account created")
