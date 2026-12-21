"""Restreint un compte « Patient App » a ses propres donnees (issue #11).

Barriere independante des User Permissions : elle s'applique aux listes
(permission_query_conditions) et a l'acces a un document precis (has_permission).
"""
import frappe

from clinique_api.install import ROLE


def _is_patient_account(user):
    if user in ("Administrator", "Guest"):
        return False
    roles = frappe.get_roles(user)
    return ROLE in roles and "System Manager" not in roles


def _patient_of(user):
    return frappe.db.get_value("Patient", {"user_id": user}, "name")


def appointment_query(user=None):
    user = user or frappe.session.user
    if not _is_patient_account(user):
        return ""
    patient = _patient_of(user)
    if not patient:
        return "1=0"
    return "`tabPatient Appointment`.`patient` = {}".format(frappe.db.escape(patient))


def appointment_has_permission(doc, ptype=None, user=None, **kwargs):
    user = user or frappe.session.user
    if not _is_patient_account(user):
        return True
    return bool(doc.patient) and doc.patient == _patient_of(user)


def user_query(user=None):
    user = user or frappe.session.user
    if not _is_patient_account(user):
        return ""
    return "`tabUser`.`name` = {}".format(frappe.db.escape(user))


def user_has_permission(doc, ptype=None, user=None, **kwargs):
    user = user or frappe.session.user
    if not _is_patient_account(user):
        return True
    return doc.name == user
