"""Rendez-vous de test, rapport et vérification de l'Email Queue (issue #5).
Run: bench --site frontend execute healthcare.clinique_rdv.run
Peut être relancé sans danger."""
import json
import frappe

COMPANY = "Clinique Noor"
RDV = [
    # patient (prénom, nom), praticien (prénom, nom), type, date, heure, cabinet
    (("Nadia", "Chraibi"), ("Salma", "Tazi"), "Check-up", "2026-12-15", "10:00:00", "Cabinet 3"),
    (("Yassine", "Fassi"), ("Karim", "Alaoui"), "Emergency", "2026-12-15", "14:00:00", "Cabinet 4"),
]


def safe(label, fn):
    try:
        fn()
        frappe.db.commit()
        print("OK      ", label)
    except Exception as e:
        frappe.db.rollback()
        print("ERROR   ", label, "->", e)


def rendez_vous():
    abbr = frappe.db.get_value("Company", COMPANY, "abbr")
    for (pf, pl), (df, dl), typ, date, heure, cab in RDV:
        patient = frappe.db.get_value("Patient", {"first_name": pf, "last_name": pl})
        prat = frappe.db.get_value("Healthcare Practitioner", {"first_name": df, "last_name": dl})
        if not patient or not prat:
            raise Exception("Patient or practitioner not found: %s %s / %s %s" % (pf, pl, df, dl))
        if frappe.db.exists("Patient Appointment", {"patient": patient, "practitioner": prat,
                                                    "appointment_date": date}):
            continue
        duree = frappe.db.get_value("Appointment Type", typ, "default_duration")
        email = frappe.db.get_value("Patient", patient, "email")
        frappe.get_doc({
            "doctype": "Patient Appointment", "company": COMPANY,
            "appointment_for": "Practitioner", "appointment_type": typ,
            "patient": patient, "patient_email": email, "practitioner": prat,
            "appointment_date": date, "appointment_time": heure, "duration": duree,
            "service_unit": cab + " - " + abbr, "status": "Scheduled",
        }).insert(ignore_permissions=True)


def rapport():
    nom = "Appointments by Practitioner"
    cfg = {
        "filters": [],
        "fields": [["practitioner_name", "Patient Appointment"],
                   ["patient_name", "Patient Appointment"],
                   ["appointment_type", "Patient Appointment"],
                   ["appointment_date", "Patient Appointment"],
                   ["appointment_time", "Patient Appointment"],
                   ["status", "Patient Appointment"]],
        "order_by": "`tabPatient Appointment`.`practitioner_name` asc",
        "add_totals_row": 0, "page_length": 20, "column_widths": {},
    }
    if frappe.db.exists("Report", nom):
        frappe.db.set_value("Report", nom, "json", json.dumps(cfg))
        return
    frappe.get_doc({"doctype": "Report", "report_name": nom, "ref_doctype": "Patient Appointment",
                    "report_type": "Report Builder", "is_standard": "No",
                    "json": json.dumps(cfg)}).insert(ignore_permissions=True)


def verifier():
    print("--- Appointments")
    for a in frappe.get_all("Patient Appointment", fields=["name", "patient_name", "practitioner_name",
                            "appointment_date", "appointment_time", "invoiced"], order_by="name"):
        print("   ", a.name, a.patient_name, "|", a.practitioner_name, "|", a.appointment_date,
              a.appointment_time, "| invoiced:", a.invoiced)
    print("--- Email Queue")
    for q in frappe.get_all("Email Queue", fields=["name", "status", "creation"],
                            order_by="creation desc", limit=10):
        dest = frappe.get_all("Email Queue Recipient", filters={"parent": q.name}, pluck="recipient")
        print("   ", q.name, q.status, dest)


def run():
    safe("Appointments", rendez_vous)
    safe("Report: Appointments by Practitioner", rapport)
    verifier()
    print("Done.")
