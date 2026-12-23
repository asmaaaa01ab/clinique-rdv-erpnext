import frappe
from frappe.permissions import add_permission, update_permission_property

ROLE = "Patient App"

# Donnees de reference : lecture seule.
READ_ONLY_DOCTYPES = ["Healthcare Practitioner", "Medical Department", "Appointment Type"]

# Donnees du patient : l'acces est limite a SON dossier par une User Permission sur « Patient ».
PATIENT_DOCTYPES = {
    "Patient": ("read",),
    "Patient Appointment": ("read", "create"),   # pas de modification ni de suppression
}

RIGHTS = ("read", "write", "create", "delete", "submit", "cancel", "amend",
          "report", "export", "import", "share", "print", "email")


def after_install():
    ensure_role()


def _set_rights(doctype, granted):
    """Accorde exactement les droits de `granted` au role, et rien d'autre."""
    add_permission(doctype, ROLE, 0)
    for ptype in RIGHTS:
        update_permission_property(doctype, ROLE, 0, ptype, 1 if ptype in granted else 0)


def ensure_role():
    """Idempotent : peut etre relance sans risque."""
    if not frappe.db.exists("Role", ROLE):
        frappe.get_doc({
            "doctype": "Role",
            "role_name": ROLE,
            "desk_access": 0,   # pas d'acces au Desk, uniquement l'API
        }).insert(ignore_permissions=True)

    for doctype in READ_ONLY_DOCTYPES:
        _set_rights(doctype, ("read",))
    for doctype, granted in PATIENT_DOCTYPES.items():
        _set_rights(doctype, granted)

    frappe.db.commit()


def ensure_user_permission(user, patient):
    """Limite `user` a sa propre fiche Patient (et donc a ses rendez-vous). Idempotent."""
    if frappe.db.exists("User Permission",
                        {"user": user, "allow": "Patient", "for_value": patient}):
        return
    frappe.get_doc({
        "doctype": "User Permission",
        "user": user,
        "allow": "Patient",
        "for_value": patient,
        "apply_to_all_doctypes": 1,
    }).insert(ignore_permissions=True)
