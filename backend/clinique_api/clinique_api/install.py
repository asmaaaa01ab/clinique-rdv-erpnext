import frappe
from frappe.permissions import add_permission, update_permission_property

ROLE = "Patient App"
# Lecture seule sur les donnees de reference. Les droits sur Patient Appointment
# et les User Permissions seront affines dans l'issue #11.
READ_ONLY_DOCTYPES = ["Healthcare Practitioner", "Medical Department", "Appointment Type"]


def after_install():
    ensure_role()


def ensure_role():
    """Idempotent : peut etre relance sans risque."""
    if not frappe.db.exists("Role", ROLE):
        frappe.get_doc({
            "doctype": "Role",
            "role_name": ROLE,
            "desk_access": 0,   # pas d'acces au Desk, uniquement l'API
        }).insert(ignore_permissions=True)

    for doctype in READ_ONLY_DOCTYPES:
        add_permission(doctype, ROLE, 0)                        # cree la permission « read »
        update_permission_property(doctype, ROLE, 0, "export", 0)   # lecture seule : pas d'export

    frappe.db.commit()
