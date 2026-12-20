import frappe

from clinique_api.install import ROLE, ensure_role, ensure_user_permission


def execute():
    ensure_role()
    patients = frappe.get_all("Patient", filters={"user_id": ["is", "set"]},
                              fields=["name", "user_id"])
    for p in patients:
        if not frappe.db.exists("User", p.user_id):
            continue
        frappe.get_doc("User", p.user_id).add_roles(ROLE)
        ensure_user_permission(p.user_id, p.name)
    frappe.db.commit()