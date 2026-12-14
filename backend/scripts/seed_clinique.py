"""Données de base de la clinique (tickets #4 et #5).
Lancement : bench --site frontend execute healthcare.seed_clinique.run
Peut être relancé sans danger : ce qui existe déjà n'est pas recréé."""
import frappe

DAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
DEPARTMENTS = ["General Medicine", "Pediatrics", "Dental"]
TYPES = [("Check-up", 15), ("Consultation", 30), ("Emergency", 20)]
PRACTITIONERS = [
    ("Amina", "Benali", "Female", "General Medicine"),
    ("Youssef", "El Idrissi", "Male", "General Medicine"),
    ("Salma", "Tazi", "Female", "Pediatrics"),
    ("Karim", "Alaoui", "Male", "Dental"),
]
PATIENTS = [
    ("Salma", "Bennani", "Female", "salma.bennani@example.com", "0612345601"),
    ("Omar", "Alami", "Male", "omar.alami@example.com", "0612345602"),
    ("Nadia", "Chraibi", "Female", "nadia.chraibi@example.com", "0612345603"),
    ("Yassine", "Fassi", "Male", "yassine.fassi@example.com", "0612345604"),
    ("Imane", "Tahiri", "Female", "imane.tahiri@example.com", "0612345605"),
]
ITEMS = [("Consultation", 200), ("Check-up", 100), ("Urgence", 300)]


def safe(label, fn):
    try:
        fn()
        frappe.db.commit()
        print("OK      ", label)
    except Exception as e:
        frappe.db.rollback()
        print("ERREUR  ", label, "->", e)


def departments():
    for d in DEPARTMENTS:
        if not frappe.db.exists("Medical Department", d):
            frappe.get_doc({"doctype": "Medical Department", "department": d}).insert(ignore_permissions=True)


def appointment_types():
    for name, dur in TYPES:
        if not frappe.db.exists("Appointment Type", name):
            frappe.get_doc({"doctype": "Appointment Type", "appointment_type": name,
                            "default_duration": dur}).insert(ignore_permissions=True)


def schedule():
    if frappe.db.exists("Practitioner Schedule", "Planning Standard"):
        return
    slots = []
    for day in DAYS:
        slots.append({"day": day, "from_time": "09:00:00", "to_time": "12:00:00"})
        slots.append({"day": day, "from_time": "14:00:00", "to_time": "17:00:00"})
    frappe.get_doc({"doctype": "Practitioner Schedule", "schedule_name": "Planning Standard",
                    "time_slots": slots}).insert(ignore_permissions=True)


def practitioners():
    for fn, ln, gender, dept in PRACTITIONERS:
        if frappe.db.exists("Healthcare Practitioner", {"first_name": fn, "last_name": ln}):
            continue
        frappe.get_doc({"doctype": "Healthcare Practitioner", "first_name": fn, "last_name": ln,
                        "gender": gender, "department": dept, "status": "Active",
                        "practitioner_schedules": [{"schedule": "Planning Standard"}]}
                       ).insert(ignore_permissions=True)


def patients():
    for fn, ln, sex, mail, tel in PATIENTS:
        if not frappe.db.exists("Patient", {"email": mail}):
            frappe.get_doc({"doctype": "Patient", "first_name": fn, "last_name": ln,
                            "sex": sex, "email": mail, "mobile": tel}).insert(ignore_permissions=True)


def base_erp():
    if not frappe.db.exists("UOM", "Nos"):
        frappe.get_doc({"doctype": "UOM", "uom_name": "Nos"}).insert(ignore_permissions=True)
    if not frappe.db.exists("Item Group", "Services"):
        frappe.get_doc({"doctype": "Item Group", "item_group_name": "Services",
                        "parent_item_group": "All Item Groups"}).insert(ignore_permissions=True)
    if not frappe.db.exists("Price List", "Standard Selling"):
        frappe.get_doc({"doctype": "Price List", "price_list_name": "Standard Selling",
                        "enabled": 1, "selling": 1,
                        "currency": frappe.defaults.get_global_default("currency") or "MAD"}
                       ).insert(ignore_permissions=True)


def items():
    for code, rate in ITEMS:
        if not frappe.db.exists("Item", code):
            frappe.get_doc({"doctype": "Item", "item_code": code, "item_name": code,
                            "item_group": "Services", "stock_uom": "Nos",
                            "is_stock_item": 0}).insert(ignore_permissions=True)
        if not frappe.db.exists("Item Price", {"item_code": code, "price_list": "Standard Selling"}):
            frappe.get_doc({"doctype": "Item Price", "item_code": code,
                            "price_list": "Standard Selling",
                            "price_list_rate": rate}).insert(ignore_permissions=True)


def practitioner_fees():
    for p in frappe.get_all("Healthcare Practitioner", pluck="name"):
        frappe.db.set_value("Healthcare Practitioner", p, {
            "op_consulting_charge_item": "Consultation", "op_consulting_charge": 200})


COMPANY = "Clinique Noor"
CABINETS = {
    ("Amina", "Benali"): "Cabinet 1",
    ("Youssef", "El Idrissi"): "Cabinet 2",
    ("Salma", "Tazi"): "Cabinet 3",
    ("Karim", "Alaoui"): "Cabinet 4",
}


def _compte(root_type=None, account_type=None, prefer=None):
    f = {"company": COMPANY, "is_group": 0}
    if root_type:
        f["root_type"] = root_type
    if account_type:
        f["account_type"] = account_type
    noms = frappe.get_all("Account", filters=f, pluck="name")
    for n in noms:
        if prefer and n.lower().startswith(prefer):
            return n
    return noms[0] if noms else None


def billing_settings():
    income = _compte(root_type="Income", prefer="service")
    receivable = _compte(account_type="Receivable")
    if not income or not receivable:
        raise Exception("Comptes introuvables (income=%s, receivable=%s)" % (income, receivable))
    s = frappe.get_doc("Healthcare Settings")
    s.op_consulting_charge_item = "Consultation"
    if not s.get("income_account"):
        s.append("income_account", {"company": COMPANY, "account": income})
    if not s.get("receivable_account"):
        s.append("receivable_account", {"company": COMPANY, "account": receivable})
    s.save(ignore_permissions=True)


def patient_email_field():
    if frappe.db.exists("Custom Field", "Patient Appointment-patient_email"):
        return
    frappe.get_doc({"doctype": "Custom Field", "dt": "Patient Appointment",
                    "fieldname": "patient_email", "label": "Patient Email",
                    "fieldtype": "Data", "options": "Email", "fetch_from": "patient.email",
                    "insert_after": "patient_name", "read_only": 1}).insert(ignore_permissions=True)


NOTIF_MESSAGE = """<p>Hello {{ doc.patient_name }},</p>
<p>Your appointment is confirmed:</p>
<ul>
  <li>Doctor: {{ doc.practitioner_name }}</li>
  <li>Date: {{ doc.appointment_date }}</li>
  <li>Time: {{ doc.appointment_time }}</li>
  <li>Type: {{ doc.appointment_type }}</li>
</ul>
<p>Clinique Noor</p>"""


def notification():
    nom = "Appointment confirmation"
    if frappe.db.exists("Notification", nom):
        return
    d = frappe.get_doc({"doctype": "Notification", "subject": "Appointment confirmation - {{ doc.practitioner_name }}",
                        "document_type": "Patient Appointment", "event": "New", "channel": "Email",
                        "enabled": 1, "message_type": "HTML", "message": NOTIF_MESSAGE,
                        "recipients": [{"receiver_by_document_field": "patient_email"}]})
    d.__newname = nom
    d.insert(ignore_permissions=True)


def cabinets():
    abbr = frappe.db.get_value("Company", COMPANY, "abbr")
    if not frappe.db.exists("Healthcare Service Unit Type", "Cabinet"):
        frappe.get_doc({"doctype": "Healthcare Service Unit Type", "service_unit_type": "Cabinet",
                        "allow_appointments": 1}).insert(ignore_permissions=True)
    root = "All Healthcare Service Units - " + abbr
    if not frappe.db.exists("Healthcare Service Unit", root):
        raise Exception("Racine introuvable : " + root)
    for unit in CABINETS.values():
        full = unit + " - " + abbr
        if not frappe.db.exists("Healthcare Service Unit", full):
            frappe.get_doc({"doctype": "Healthcare Service Unit", "healthcare_service_unit_name": unit,
                            "parent_healthcare_service_unit": root, "service_unit_type": "Cabinet",
                            "company": COMPANY, "is_group": 0}).insert(ignore_permissions=True)
    for (fn, ln), unit in CABINETS.items():
        name = frappe.db.get_value("Healthcare Practitioner", {"first_name": fn, "last_name": ln})
        doc = frappe.get_doc("Healthcare Practitioner", name)
        for row in doc.practitioner_schedules:
            row.service_unit = unit + " - " + abbr
        doc.save(ignore_permissions=True)


def run():
    safe("Départements", departments)
    safe("Types de rendez-vous", appointment_types)
    safe("Planning Standard", schedule)
    safe("Praticiens", practitioners)
    safe("5 patients", patients)
    safe("Unité, groupe et liste de prix", base_erp)
    safe("Articles et prix", items)
    safe("Tarif des praticiens", practitioner_fees)
    safe("Facturation (article et comptes)", billing_settings)
    safe("Cabinets et praticiens", cabinets)
    safe("Champ Patient Email", patient_email_field)
    safe("Notification de confirmation", notification)
    print("Sociétés :", frappe.get_all("Company", pluck="name"))
    print("Terminé.")
