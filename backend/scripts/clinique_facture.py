"""Create > Invoice button on the Patient Appointment form (issue #5).
Install: bench --site frontend execute healthcare.clinique_facture.installer"""
import frappe

SCRIPT_JS = """
frappe.ui.form.on("Patient Appointment", {
  refresh(frm) {
    if (frm.is_new() || frm.doc.invoiced || frm.doc.status === "Cancelled") return;
    frm.add_custom_button(__("Invoice"), () => {
      frappe.call({
        method: "healthcare.clinique_facture.creer_facture",
        args: { appointment: frm.doc.name },
        freeze: true,
        freeze_message: __("Creating invoice..."),
        callback(r) {
          if (r.message) {
            frappe.show_alert({ message: __("Invoice {0} created", [r.message]), indicator: "green" });
            frappe.set_route("Form", "Sales Invoice", r.message);
          }
        },
      });
    }, __("Create"));
  },
});
"""


@frappe.whitelist()
def creer_facture(appointment):
    appt = frappe.get_doc("Patient Appointment", appointment)
    if appt.invoiced:
        frappe.throw("This appointment is already invoiced.")

    prat = frappe.db.get_value("Healthcare Practitioner", appt.practitioner,
                               ["op_consulting_charge_item", "op_consulting_charge"], as_dict=True) or {}
    item = prat.get("op_consulting_charge_item") or frappe.db.get_single_value(
        "Healthcare Settings", "op_consulting_charge_item")
    if not item:
        frappe.throw("No consultation item set (practitioner or Healthcare Settings).")
    rate = prat.get("op_consulting_charge") or frappe.db.get_value(
        "Item Price", {"item_code": item, "price_list": "Standard Selling"}, "price_list_rate") or 0

    customer = frappe.db.get_value("Patient", appt.patient, "customer")
    if not customer:
        frappe.throw("The patient has no linked customer (Healthcare Settings > Link Customer to Patient).")

    income = frappe.db.get_value("Party Account", {
        "parent": "Healthcare Settings", "parentfield": "income_account",
        "company": appt.company}, "account")

    inv = frappe.new_doc("Sales Invoice")
    inv.company = appt.company
    inv.customer = customer
    inv.patient = appt.patient
    inv.posting_date = frappe.utils.today()
    inv.due_date = frappe.utils.today()
    row = {"item_code": item, "qty": 1, "rate": rate,
           "description": "Consultation - %s (%s)" % (appt.practitioner_name, appt.appointment_type)}
    if income:
        row["income_account"] = income
    inv.append("items", row)
    inv.set_missing_values()
    inv.insert(ignore_permissions=True)
    inv.submit()

    frappe.db.set_value("Patient Appointment", appt.name,
                        {"invoiced": 1, "ref_sales_invoice": inv.name})
    return inv.name


def installer():
    nom = "Invoice appointment"
    if frappe.db.exists("Client Script", "Facture rendez-vous"):
        frappe.delete_doc("Client Script", "Facture rendez-vous", ignore_permissions=True)
    if frappe.db.exists("Client Script", nom):
        frappe.db.set_value("Client Script", nom, "script", SCRIPT_JS)
    else:
        d = frappe.get_doc({"doctype": "Client Script", "dt": "Patient Appointment",
                            "view": "Form", "enabled": 1, "script": SCRIPT_JS})
        d.__newname = nom
        d.insert(ignore_permissions=True)
    frappe.db.commit()
    frappe.clear_cache()
    print("OK  Create > Invoice button installed")
