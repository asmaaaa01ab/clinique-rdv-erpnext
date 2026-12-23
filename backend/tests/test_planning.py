"""Tests des regles de planning (creneaux, annulation) : pas besoin d'ERPNext."""
import ast
import pathlib
from datetime import date, datetime, timedelta

from clinique_api.planning import (
    can_cancel, generate_slots, merge_intervals, parse_hhmm, start_of, to_hhmm, to_minutes,
)

API = pathlib.Path(__file__).resolve().parents[1] / "clinique_api" / "clinique_api" / "api.py"
H = 60


def rows(*plages, day="Monday", unit="Cabinet 1"):
    return [{"service_unit": unit, "day": day, "start": a * H, "end": b * H} for a, b in plages]


def times(slots, only_free=False):
    return [s["time"] for s in slots if s["free"] or not only_free]


def test_conversions():
    assert to_minutes(timedelta(hours=9, minutes=15)) == 555
    assert to_minutes("09:15:00") == 555
    assert to_hhmm(555) == "09:15"
    assert parse_hhmm("09:15") == "09:15"
    assert parse_hhmm("9:15") is None
    assert parse_hhmm("25:00") is None
    assert parse_hhmm(None) is None


def test_slots_follow_appointment_duration():
    out = generate_slots("Monday", rows((9, 10)), 15, [])
    assert times(out) == ["09:00", "09:15", "09:30", "09:45"]
    out = generate_slots("Monday", rows((9, 10)), 30, [])
    assert times(out) == ["09:00", "09:30"]


def test_last_slot_must_fit_in_the_schedule():
    out = generate_slots("Monday", rows((9, 10)), 20, [])
    assert times(out) == ["09:00", "09:20", "09:40"]
    assert generate_slots("Monday", rows((9, 10)), 45, [])[0]["time"] == "09:00"
    assert len(generate_slots("Monday", rows((9, 10)), 45, [])) == 1


def test_other_weekday_gives_nothing():
    assert generate_slots("Tuesday", rows((9, 12)), 30, []) == []


def test_consecutive_rows_are_merged():
    out = generate_slots("Monday", rows((9, 10), (10, 11)), 30, [])
    assert times(out) == ["09:00", "09:30", "10:00", "10:30"]
    # un creneau de 45 min peut chevaucher la jonction 10h
    out = generate_slots("Monday", rows((9, 10), (10, 11)), 45, [])
    assert times(out) == ["09:00", "09:45"]
    assert merge_intervals([(9, 10), (10, 12), (14, 15)]) == [(9, 12), (14, 15)]


def test_booked_appointments_are_not_free():
    busy = [(9 * H, 9 * H + 15)]
    out = generate_slots("Monday", rows((9, 10)), 15, busy)
    assert times(out, only_free=True) == ["09:15", "09:30", "09:45"]
    assert times(out) == ["09:00", "09:15", "09:30", "09:45"]


def test_long_type_is_blocked_by_overlapping_appointment():
    busy = [(9 * H + 15, 9 * H + 30)]            # RDV de 15 min a 9h15
    out = generate_slots("Monday", rows((9, 10)), 30, busy)
    assert times(out, only_free=True) == ["09:30"]  # 9h00-9h30 chevauche 9h15


def test_past_times_today_are_not_free():
    out = generate_slots("Monday", rows((9, 11)), 30, [], now_minute=9 * H + 40)
    assert times(out, only_free=True) == ["10:00", "10:30"]


def test_two_cabinets_are_kept_separate():
    r = rows((9, 10), unit="Cabinet 1") + rows((9, 10), unit="Cabinet 2")
    out = generate_slots("Monday", r, 30, [])
    assert [s["service_unit"] for s in out] == ["Cabinet 1", "Cabinet 2", "Cabinet 1", "Cabinet 2"]


def test_zero_duration_is_safe():
    assert generate_slots("Monday", rows((9, 10)), 0, []) == []


def test_can_cancel_rules():
    now = datetime(2026, 12, 14, 10, 0)
    future = now + timedelta(days=1)
    assert can_cancel("Scheduled", 0, future, now)
    assert can_cancel("Open", 0, future, now)
    assert not can_cancel("Cancelled", 0, future, now)
    assert not can_cancel("Closed", 0, future, now)
    assert not can_cancel("Scheduled", 1, future, now)             # facture
    assert not can_cancel("Scheduled", 0, now - timedelta(minutes=1), now)  # passe


def test_start_of():
    assert start_of(date(2026, 12, 14), timedelta(hours=9, minutes=30)) == datetime(2026, 12, 14, 9, 30)


def test_api_exposes_and_protects_mobile_functions():
    tree = ast.parse(API.read_text(encoding="utf-8"))
    funcs = {n.name: n for n in tree.body if isinstance(n, ast.FunctionDef)}
    for name in ("doctors", "appointment_types", "slots", "book", "my_appointments", "cancel_appointment"):
        decorators = [ast.unparse(d) for d in funcs[name].decorator_list]
        assert any(d.startswith("frappe.whitelist") for d in decorators), name
        assert not any("allow_guest" in d for d in decorators), name   # connecte obligatoire
    for name in ("book", "cancel_appointment"):
        decorators = [ast.unparse(d) for d in funcs[name].decorator_list]
        assert any("POST" in d for d in decorators), name


def test_book_and_cancel_check_the_connected_patient():
    text = API.read_text(encoding="utf-8")
    assert text.count("_patient_of_session()") >= 3     # book, my_appointments, cancel
    assert "for_update=True" in text                    # verrou anti double reservation
