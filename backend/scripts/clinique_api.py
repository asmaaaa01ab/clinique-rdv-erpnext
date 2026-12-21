"""API de l'application mobile (issue #10) : /api/method/healthcare.clinique_api.<fonction>
Install: bench --site <site> execute healthcare.clinique_api.installer"""
import frappe
from frappe.utils import getdate, nowdate, now_datetime, to_timedelta


def _demo_password():
    pwd = frappe.conf.get("clinique_demo_password")
    if not pwd:
        frappe.throw("Definir d'abord : bench --site <site> set-config "
                     "clinique_demo_password '<mot de passe>'")
    return pwd


# ---------- utilitaires ----------
def _minutes(v):
    return int(to_timedelta(v).total_seconds() // 60)


def _hhmm(minutes):
    return "%02d:%02d" % (minutes // 60, minutes % 60)


def _patient():
    p = frappe.db.get_value("Patient", {"user_id": frappe.session.user})
    if not p:
        frappe.throw("Aucun patient lié à ce compte.", frappe.PermissionError)
    return p


def _token_for(user):
    doc = frappe.get_doc("User", user)
    if not doc.api_key:
        doc.api_key = frappe.generate_hash(length=15)
    secret = frappe.generate_hash(length=15)
    doc.api_secret = secret
    doc.save(ignore_permissions=True)
    frappe.db.commit()
    return "%s:%s" % (doc.api_key, secret)


def _appt(name):
    a = frappe.db.get_value("Patient Appointment", name, [
        "name", "practitioner_name", "department", "appointment_type", "appointment_date",
        "appointment_time", "service_unit", "status", "invoiced"], as_dict=True)
    return {"id": a.name, "doctor_name": a.practitioner_name, "department": a.department,
            "appointment_type": a.appointment_type, "date": str(a.appointment_date),
            "time": _hhmm(_minutes(a.appointment_time)), "service_unit": a.service_unit,
            "status": a.status, "invoiced": 1 if a.invoiced else 0}


# ---------- public ----------
@frappe.whitelist(allow_guest=True)
def ping():
    return "ok"


@frappe.whitelist(allow_guest=True)
def login(email, password):
    from frappe.utils.password import check_password
    email = (email or "").strip().lower()
    try:
        check_password(email, password)
    except Exception:
        frappe.throw("E-mail ou mot de passe incorrect.", frappe.AuthenticationError)
    if not frappe.db.get_value("User", email, "enabled"):
        frappe.throw("Compte désactivé.", frappe.AuthenticationError)
    return {"token": _token_for(email),
            "full_name": frappe.db.get_value("User", email, "full_name")}


@frappe.whitelist(allow_guest=True)
def register_patient(first_name, last_name, email, mobile, password):
    email = (email or "").strip().lower()
    if "@" not in email:
        frappe.throw("Adresse e-mail invalide.")
    if len(password or "") < 8:
        frappe.throw("Le mot de passe doit contenir au moins 8 caractères.")
    if frappe.db.exists("User", email):
        frappe.throw("Un compte existe déjà avec cet e-mail.")
    _create_user(email, first_name, last_name, password)
    frappe.get_doc({"doctype": "Patient", "first_name": first_name, "last_name": last_name,
                    "sex": "Female", "email": email, "mobile": mobile,
                    "user_id": email}).insert(ignore_permissions=True)
    return {"token": _token_for(email), "full_name": ("%s %s" % (first_name, last_name)).strip()}


# ---------- connecté ----------
@frappe.whitelist()
def doctors():
    rows = frappe.get_all("Healthcare Practitioner", filters={"status": "Active"},
                          fields=["name", "practitioner_name", "department", "op_consulting_charge"],
                          order_by="practitioner_name")
    return [{"id": r.name, "name": r.practitioner_name, "department": r.department or "",
             "fee": r.op_consulting_charge or 0} for r in rows]


@frappe.whitelist()
def appointment_types():
    return [{"name": t.name, "duration": t.default_duration or 30}
            for t in frappe.get_all("Appointment Type", fields=["name", "default_duration"],
                                    order_by="default_duration")]


@frappe.whitelist()
def slots(practitioner, date, appointment_type):
    day = getdate(date)
    if day < getdate(nowdate()):
        return []
    duration = int(frappe.db.get_value("Appointment Type", appointment_type, "default_duration") or 30)
    weekday = day.strftime("%A")
    busy = [(_minutes(a.appointment_time), _minutes(a.appointment_time) + int(a.duration or 30))
            for a in frappe.get_all("Patient Appointment",
                                    filters={"practitioner": practitioner, "appointment_date": day,
                                             "status": ["not in", ["Cancelled", "Closed"]]},
                                    fields=["appointment_time", "duration"])]
    now_min = _minutes(now_datetime().strftime("%H:%M:%S")) if day == getdate(nowdate()) else -1
    out = []
    prat = frappe.get_doc("Healthcare Practitioner", practitioner)
    for row in prat.practitioner_schedules:
        sched = frappe.get_doc("Practitioner Schedule", row.schedule)
        for ts in sched.time_slots:
            if ts.day != weekday:
                continue
            t, end = _minutes(ts.from_time), _minutes(ts.to_time)
            while t + duration <= end:
                free = t > now_min and not any(t < b1 and b0 < t + duration for b0, b1 in busy)
                out.append({"time": _hhmm(t), "free": free, "service_unit": row.service_unit})
                t += duration
    return sorted(out, key=lambda s: s["time"])


@frappe.whitelist()
def book(practitioner, appointment_type, date, time):
    patient = _patient()
    libre = [s for s in slots(practitioner, date, appointment_type) if s["time"] == time and s["free"]]
    if not libre:
        frappe.throw("Ce créneau n'est plus disponible.")
    company = (frappe.defaults.get_global_default("company")
               or frappe.db.get_value("Company", {}, "name"))
    doc = frappe.get_doc({
        "doctype": "Patient Appointment", "company": company, "appointment_for": "Practitioner",
        "appointment_type": appointment_type, "patient": patient,
        "patient_email": frappe.db.get_value("Patient", patient, "email"),
        "practitioner": practitioner, "appointment_date": date, "appointment_time": time + ":00",
        "duration": frappe.db.get_value("Appointment Type", appointment_type, "default_duration"),
        "service_unit": libre[0]["service_unit"], "status": "Scheduled"})
    doc.insert(ignore_permissions=True)
    frappe.db.commit()
    return _appt(doc.name)


@frappe.whitelist()
def my_appointments():
    patient = frappe.db.get_value("Patient", {"user_id": frappe.session.user})
    if not patient:
        return []
    names = frappe.get_all("Patient Appointment", filters={"patient": patient},
                           order_by="appointment_date asc, appointment_time asc", pluck="name")
    return [_appt(n) for n in names]


# ---------- installation ----------
def _create_user(email, first, last, password):
    u = frappe.get_doc({"doctype": "User", "email": email, "first_name": first,
                        "last_name": last or "", "enabled": 1, "send_welcome_email": 0,
                        "new_password": password})
    role = "Patient App" if frappe.db.exists("Role", "Patient App") else "Patient"
    if frappe.db.exists("Role", role):
        u.append("roles", {"role": role})
    u.flags.ignore_password_policy = True
    u.insert(ignore_permissions=True)


def installer():
    import frappe.installer
    from frappe.utils.password import update_password
    frappe.installer.update_site_config("allow_cors", "*")
    print("OK  CORS enabled (allow_cors = *)")
    pwd = _demo_password()
    n = 0
    for p in frappe.get_all("Patient", fields=["name", "first_name", "last_name", "email", "user_id"]):
        if not p.email:
            continue
        if frappe.db.exists("User", p.email):
            # compte déjà créé (par exemple par Healthcare) : mot de passe connu, compte actif
            update_password(p.email, pwd)
            frappe.db.set_value("User", p.email, "enabled", 1)
        else:
            _create_user(p.email, p.first_name, p.last_name, pwd)
        if p.user_id != p.email:
            frappe.db.set_value("Patient", p.name, "user_id", p.email)
        n += 1
    frappe.db.commit()
    print("OK  %d demo accounts ready" % n)
