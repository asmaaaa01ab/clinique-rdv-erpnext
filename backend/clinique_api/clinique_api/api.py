import frappe
from frappe import _
from frappe.rate_limiter import rate_limit
from frappe.utils import cint, getdate, now_datetime, nowdate, validate_email_address
from frappe.utils.password import check_password
from clinique_api.install import ROLE, ensure_user_permission
from clinique_api.planning import (
    can_cancel, generate_slots, parse_hhmm, start_of, to_hhmm, to_minutes,
)

MIN_PASSWORD_LENGTH = 8


@frappe.whitelist(allow_guest=True, methods=["POST"])
@rate_limit(limit=10, seconds=60 * 60)
def register_patient(first_name, last_name, email, password, sex, mobile=None, dob=None):
    """Cree un User (role « Patient App ») et le Patient lie.

    POST /api/method/clinique_api.api.register_patient
    """
    email = (email or "").strip().lower()
    first_name = (first_name or "").strip()
    last_name = (last_name or "").strip()

    if not first_name or not last_name:
        frappe.throw(_("Nom et prenom obligatoires"), frappe.ValidationError)
    validate_email_address(email, throw=True)
    if len(password or "") < MIN_PASSWORD_LENGTH:
        frappe.throw(
            _("Le mot de passe doit contenir au moins {0} caracteres").format(MIN_PASSWORD_LENGTH),
            frappe.ValidationError,
        )
    if frappe.db.exists("User", email):
        frappe.throw(_("Un compte existe deja avec cet email"), frappe.DuplicateEntryError)

    user = frappe.get_doc({
        "doctype": "User",
        "email": email,
        "first_name": first_name,
        "last_name": last_name,
        "mobile_no": mobile,
        "enabled": 1,
        "user_type": "Website User",
        "send_welcome_email": 0,
        "new_password": password,
    })
    user.flags.ignore_permissions = True
    user.insert()
    user.add_roles(ROLE)

    patient = frappe.get_doc({
        "doctype": "Patient",
        "first_name": first_name,
        "last_name": last_name,
        "sex": sex,
        "email": email,
        "mobile": mobile,
        "dob": dob,
        "user_id": email,
    })
    patient.flags.ignore_permissions = True
    patient.insert()
    ensure_user_permission(email, patient.name)
    # En cas d'erreur avant ce point, Frappe annule toute la transaction :
    # on ne laisse jamais un User sans Patient.
    frappe.local.response["http_status_code"] = 201
    return {"message": "Compte cree", "user": email, "patient": patient.name}


@frappe.whitelist(allow_guest=True, methods=["POST"])
@rate_limit(limit=20, seconds=15 * 60)
def login(email, password):
    """Authentifie un patient et renvoie un jeton API.
    POST /api/method/clinique_api.api.login
    """
    email = (email or "").strip().lower()
    erreur = _("E-mail ou mot de passe incorrect")
    try:
        check_password(email, password)
    except frappe.AuthenticationError:
        frappe.throw(erreur, frappe.AuthenticationError)   # même message : pas d'énumération
    if not frappe.db.get_value("User", email, "enabled") or \
            not frappe.db.exists("Patient", {"user_id": email}):
        frappe.throw(erreur, frappe.AuthenticationError)

    user = frappe.get_doc("User", email)
    if not user.api_key:
        user.api_key = frappe.generate_hash(length=15)
    secret = frappe.generate_hash(length=15)
    user.api_secret = secret
    user.flags.ignore_permissions = True
    user.save()
    return {"token": f"{user.api_key}:{secret}", "full_name": user.full_name}


APPOINTMENT_FIELDS = [
    "name", "practitioner_name", "department", "appointment_type", "appointment_date",
    "appointment_time", "duration", "service_unit", "status", "invoiced",
]


def _patient_of_session():
    """Fiche patient du compte connecte (jamais lue depuis la requete)."""
    patient = frappe.db.get_value("Patient", {"user_id": frappe.session.user}, "name")
    if not patient:
        frappe.throw(_("Aucune fiche patient liee a ce compte"), frappe.DoesNotExistError)
    return patient


def _appointment_dict(row):
    start = start_of(row.appointment_date, row.appointment_time)
    return {
        "id": row.name,
        "doctor_name": row.practitioner_name or "",
        "department": row.department or "",
        "appointment_type": row.appointment_type,
        "date": str(row.appointment_date),
        "time": to_hhmm(to_minutes(row.appointment_time)),
        "duration": row.duration,
        "service_unit": row.service_unit or "",
        "status": row.status,
        "invoiced": 1 if row.invoiced else 0,
        "can_cancel": can_cancel(row.status, row.invoiced, start, now_datetime()),
    }


def _appointment_type_duration(appointment_type):
    duration = frappe.db.get_value("Appointment Type", appointment_type, "default_duration")
    if duration is None and not frappe.db.exists("Appointment Type", appointment_type):
        frappe.throw(_("Type de rendez-vous inconnu"), frappe.DoesNotExistError)
    return cint(duration) or 30


def _free_slots(practitioner, date, appointment_type):
    """Creneaux du jour : Planning du praticien, duree du type, rendez-vous deja pris."""
    day = getdate(date)
    if day < getdate(nowdate()):
        return []
    duration = _appointment_type_duration(appointment_type)

    busy = [
        (to_minutes(a.appointment_time), to_minutes(a.appointment_time) + (cint(a.duration) or 30))
        for a in frappe.get_all(
            "Patient Appointment",
            filters={
                "practitioner": practitioner,
                "appointment_date": day,
                "status": ["not in", ["Cancelled", "Closed", "Expired", "No Show"]],
            },
            fields=["appointment_time", "duration"],
        )
    ]
    now = now_datetime()
    now_minute = now.hour * 60 + now.minute if day == getdate(nowdate()) else -1

    rows = []
    for link in frappe.get_doc("Healthcare Practitioner", practitioner).practitioner_schedules:
        schedule = frappe.get_doc("Practitioner Schedule", link.schedule)
        for ts in schedule.time_slots:
            rows.append({
                "service_unit": link.service_unit,
                "day": ts.day,
                "start": to_minutes(ts.from_time),
                "end": to_minutes(ts.to_time),
            })
    return generate_slots(day.strftime("%A"), rows, duration, busy, now_minute)


@frappe.whitelist(methods=["GET"])
def doctors():
    """Medecins actifs.  GET /api/method/clinique_api.api.doctors"""
    rows = frappe.get_all(
        "Healthcare Practitioner",
        filters={"status": "Active"},
        fields=["name", "practitioner_name", "department", "op_consulting_charge"],
        order_by="practitioner_name",
    )
    return [
        {"id": r.name, "name": r.practitioner_name, "department": r.department or "",
         "fee": r.op_consulting_charge or 0}
        for r in rows
    ]


@frappe.whitelist(methods=["GET"])
def appointment_types():
    """Types de rendez-vous et leur duree.  GET /api/method/clinique_api.api.appointment_types"""
    rows = frappe.get_all("Appointment Type", fields=["name", "default_duration"], order_by="default_duration")
    return [{"name": r.name, "duration": cint(r.default_duration) or 30} for r in rows]


@frappe.whitelist(methods=["GET"])
def slots(practitioner, date, appointment_type):
    """Creneaux d'un medecin pour un jour (date AAAA-MM-JJ).

    GET /api/method/clinique_api.api.slots
    """
    if not frappe.db.exists("Healthcare Practitioner", practitioner):
        frappe.throw(_("Medecin inconnu"), frappe.DoesNotExistError)
    try:
        getdate(date)
    except Exception:
        frappe.throw(_("Date invalide (format AAAA-MM-JJ)"), frappe.ValidationError)
    return _free_slots(practitioner, date, appointment_type)


@frappe.whitelist(methods=["POST"])
def book(practitioner, appointment_type, date, time):
    """Cree un Patient Appointment pour le patient connecte.

    POST /api/method/clinique_api.api.book
    409 si le creneau est deja pris : la verification et la creation se font
    apres avoir verrouille la fiche du medecin, donc deux demandes simultanees
    ne peuvent pas prendre le meme creneau.
    """
    patient = _patient_of_session()
    time = parse_hhmm(time)
    if not time:
        frappe.throw(_("Heure invalide (format HH:MM)"), frappe.ValidationError)
    try:
        getdate(date)
    except Exception:
        frappe.throw(_("Date invalide (format AAAA-MM-JJ)"), frappe.ValidationError)

    # Verrou sur le medecin jusqu'a la fin de la requete (commit automatique de Frappe).
    if not frappe.db.get_value("Healthcare Practitioner", practitioner, "name", for_update=True):
        frappe.throw(_("Medecin inconnu"), frappe.DoesNotExistError)

    free = [s for s in _free_slots(practitioner, date, appointment_type) if s["time"] == time and s["free"]]
    if not free:
        frappe.throw(_("Ce creneau n'est plus disponible"), frappe.DuplicateEntryError)

    company = frappe.defaults.get_global_default("company") or frappe.db.get_value("Company", {}, "name")
    doc = frappe.get_doc({
        "doctype": "Patient Appointment",
        "company": company,
        "appointment_for": "Practitioner",
        "appointment_type": appointment_type,
        "patient": patient,
        "patient_email": frappe.db.get_value("Patient", patient, "email"),
        "practitioner": practitioner,
        "appointment_date": date,
        "appointment_time": time + ":00",
        "duration": _appointment_type_duration(appointment_type),
        "service_unit": free[0]["service_unit"],
        "status": "Scheduled",
    })
    doc.flags.ignore_permissions = True
    doc.insert()

    frappe.local.response["http_status_code"] = 201
    return _appointment_dict(frappe.get_doc("Patient Appointment", doc.name))


@frappe.whitelist(methods=["GET"])
def my_appointments(status=None, limit=20, start=0):
    """Rendez-vous du patient connecte (les plus recents d'abord).

    GET /api/method/clinique_api.api.my_appointments
    """
    patient = _patient_of_session()
    filters = {"patient": patient}   # filtre impose cote serveur : jamais lu depuis la requete
    if status:
        filters["status"] = status

    rows = frappe.get_list(
        "Patient Appointment",
        filters=filters,
        fields=APPOINTMENT_FIELDS,
        order_by="appointment_date desc, appointment_time desc",
        limit_start=cint(start),
        limit_page_length=min(cint(limit) or 20, 100),
    )
    return [_appointment_dict(r) for r in rows]


@frappe.whitelist(methods=["POST"])
def cancel_appointment(appointment):
    """Annule un rendez-vous du patient connecte.

    POST /api/method/clinique_api.api.cancel_appointment
    Refuse : rendez-vous d'un autre patient (404, meme message que s'il n'existe pas),
    rendez-vous passe, deja annule ou facture (417).
    """
    patient = _patient_of_session()
    owner = frappe.db.get_value("Patient Appointment", appointment, "patient")
    if owner != patient:
        frappe.throw(_("Rendez-vous introuvable"), frappe.DoesNotExistError)

    doc = frappe.get_doc("Patient Appointment", appointment)
    start = start_of(doc.appointment_date, doc.appointment_time)
    if not can_cancel(doc.status, doc.invoiced, start, now_datetime()):
        frappe.throw(
            _("Ce rendez-vous ne peut plus etre annule (passe, deja annule ou facture)"),
            frappe.ValidationError,
        )
    # set_value et non save() : avec save(), Healthcare laissait le statut a « Scheduled »
    # (constate sur ERPNext v15), l'annulation etait donc perdue.
    frappe.db.set_value("Patient Appointment", appointment, "status", "Cancelled")
    doc.notify_update()
    return _appointment_dict(frappe.get_doc("Patient Appointment", appointment))
