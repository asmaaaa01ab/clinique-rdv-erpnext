"""Tests simples des scripts ERPNext, sans avoir besoin d'ERPNext ni de frappe."""
import ast
import pathlib

SCRIPTS = pathlib.Path(__file__).resolve().parents[1] / "scripts"
ROOT = SCRIPTS.parents[1]
API_FUNCTIONS = {"ping", "login", "register_patient", "doctors", "appointment_types",
                 "slots", "book", "my_appointments"}


def _tree(name):
    return ast.parse((SCRIPTS / name).read_text(encoding="utf-8"), filename=name)


def test_all_scripts_are_valid_python():
    for f in SCRIPTS.glob("*.py"):
        compile(f.read_text(encoding="utf-8"), str(f), "exec")


def test_api_exposes_the_documented_functions():
    funcs = {n.name: n for n in ast.walk(_tree("clinique_api.py")) if isinstance(n, ast.FunctionDef)}
    assert API_FUNCTIONS <= set(funcs)
    assert "installer" in funcs


def test_api_functions_are_whitelisted():
    for node in ast.walk(_tree("clinique_api.py")):
        if isinstance(node, ast.FunctionDef) and node.name in API_FUNCTIONS:
            decorators = [ast.unparse(d) for d in node.decorator_list]
            assert any(d.startswith("frappe.whitelist") for d in decorators), node.name


def test_api_doc_lists_every_function():
    doc = (ROOT / "docs" / "api.md").read_text(encoding="utf-8")
    for name in API_FUNCTIONS:
        assert name in doc, name


def test_install_scripts_run_every_script():
    for installer in ("install_docker.ps1", "install_wsl.sh"):
        text = (SCRIPTS / installer).read_text(encoding="utf-8")
        for step in ("seed_clinique.run", "clinique_facture.installer", "clinique_email.installer",
                     "clinique_api.installer", "clinique_rdv.run"):
            assert step in text, (installer, step)
