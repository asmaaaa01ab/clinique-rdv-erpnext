"""Regles de planning sans dependance a Frappe (testables avec pytest seul)."""
import re
from datetime import datetime, time, timedelta

TIME_RE = re.compile(r"^([01]\d|2[0-3]):([0-5]\d)$")
CANCELLABLE_STATUSES = ("Open", "Scheduled")


def to_minutes(value):
    """Convertit un timedelta, un time ou « HH:MM[:SS] » en minutes depuis minuit."""
    if isinstance(value, timedelta):
        return int(value.total_seconds() // 60)
    if isinstance(value, time):
        return value.hour * 60 + value.minute
    hours, minutes = str(value).split(":")[:2]
    return int(hours) * 60 + int(minutes)


def to_hhmm(minutes):
    return "%02d:%02d" % (minutes // 60, minutes % 60)


def parse_hhmm(value):
    """Valide « HH:MM » et renvoie le texte tel quel, sinon None."""
    value = (value or "").strip()
    return value if TIME_RE.match(value) else None


def merge_intervals(intervals):
    """Fusionne les plages qui se touchent ou se chevauchent : [(8h, 12h), (12h, 15h)] -> [(8h, 15h)]."""
    merged = []
    for start, end in sorted(intervals):
        if merged and start <= merged[-1][1]:
            merged[-1] = (merged[-1][0], max(merged[-1][1], end))
        else:
            merged.append((start, end))
    return merged


def generate_slots(weekday, schedule_rows, duration, busy, now_minute=-1):
    """Liste les creneaux d'une journee.

    weekday        : « Monday », « Tuesday »... (comme dans Practitioner Schedule)
    schedule_rows  : [{"service_unit", "day", "start", "end"}] (minutes depuis minuit)
    duration       : duree du type de rendez-vous, en minutes
    busy           : [(debut, fin)] des rendez-vous deja pris, en minutes
    now_minute     : heure actuelle en minutes si la date est aujourd'hui, sinon -1
    Retourne [{"time": "HH:MM", "free": bool, "service_unit": str}] trie par heure.
    """
    if duration <= 0:
        return []
    by_unit = {}
    for row in schedule_rows:
        if row["day"] == weekday:
            by_unit.setdefault(row.get("service_unit") or "", []).append((row["start"], row["end"]))

    slots = []
    for unit, intervals in by_unit.items():
        for start, end in merge_intervals(intervals):
            t = start
            while t + duration <= end:
                free = t > now_minute and not any(t < b_end and b_start < t + duration for b_start, b_end in busy)
                slots.append({"time": to_hhmm(t), "free": free, "service_unit": unit})
                t += duration
    return sorted(slots, key=lambda s: s["time"])


def can_cancel(status, invoiced, start, now):
    """Un patient peut annuler un RDV a venir, non facture, encore ouvert ou planifie."""
    return status in CANCELLABLE_STATUSES and not invoiced and start > now


def start_of(date_value, time_value):
    """Date + heure d'un rendez-vous (date de la base + Time de la base)."""
    return datetime.combine(date_value, time.min) + timedelta(minutes=to_minutes(time_value))
