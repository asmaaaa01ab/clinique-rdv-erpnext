import pathlib
import sys

# Permet d'importer clinique_api.planning (sans Frappe) depuis les tests.
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "clinique_api"))
