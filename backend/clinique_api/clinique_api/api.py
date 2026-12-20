import frappe
from frappe import _
from frappe.rate_limiter import rate_limit
from frappe.utils import cint, validate_email_address
from frappe.utils.password import check_password
from clinique_api.install import ROLE, ensure_user_permission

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


@frappe.whitelist(methods=["GET"])
def my_appointments(status=None, limit=20, start=0):
    """Rendez-vous du patient connecte (les plus recents d'abord).

    GET /api/method/clinique_api.api.my_appointments
    """
    user = frappe.session.user
    patient = frappe.db.get_value("Patient", {"user_id": user}, "name")
    if not patient:
        frappe.throw(_("Aucune fiche patient liee a ce compte"), frappe.DoesNotExistError)

    filters = {"patient": patient}   # filtre impose cote serveur : jamais lu depuis la requete
    if status:
        filters["status"] = status

    return frappe.get_list(
        "Patient Appointment",
        filters=filters,
        fields=[
            "name", "patient", "patient_name", "practitioner", "practitioner_name",
            "department", "appointment_type", "appointment_date",
            "appointment_time", "duration", "status",
        ],
        order_by="appointment_date desc, appointment_time desc",
        limit_start=cint(start),
        limit_page_length=min(cint(limit) or 20, 100),
    )
