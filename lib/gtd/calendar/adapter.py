"""Non-interactive operations using pinned khal 0.14's storage and ETag checks."""
import argparse
import datetime as dt
import json
import sys

import icalendar
import pytz
from dateutil.rrule import rrulestr
from khal.cli_utils import build_collection
from khal.settings import get_config


def parser():
    root = argparse.ArgumentParser(allow_abbrev=False)
    commands = root.add_subparsers(dest="command", required=True)
    for command in ("calendars", "events", "show", "create", "edit", "delete"):
        sub = commands.add_parser(command, allow_abbrev=False)
        sub.add_argument("--config")
        if command == "calendars":
            continue
        sub.add_argument("--calendar", required=True)
        if command == "events":
            sub.add_argument("--from", dest="start", required=True)
            sub.add_argument("--to", dest="end", required=True)
            continue
        if command == "create":
            sub.add_argument("--summary", required=True)
            sub.add_argument("--start", required=True)
            sub.add_argument("--end", required=True)
            for field in ("timezone", "description", "location"):
                sub.add_argument("--" + field)
            sub.add_argument("--allow-managed", action="store_true")
            continue
        sub.add_argument("--href", required=True)
        if command == "show":
            continue
        sub.add_argument("--uid", required=True)
        sub.add_argument("--expect-etag", required=True)
        sub.add_argument("--scope", choices=("single", "series"), required=True)
        sub.add_argument("--allow-managed", action="store_true")
        if command == "edit":
            for field in ("summary", "description", "location", "start", "end", "timezone", "rrule"):
                sub.add_argument("--" + field)
    return root


def parse_arguments():
    root = parser()
    seen = set()
    for token in sys.argv[1:]:
        if token.startswith("--"):
            flag = token.split("=", 1)[0]
            if flag in seen:
                root.error("Repeated option: " + flag)
            seen.add(flag)
    return root.parse_args()


def event_data(event):
    calendar = icalendar.Calendar.from_ical(event.raw)
    components = calendar.walk("VEVENT")
    return {
        "calendar": event.calendar, "href": event.href, "uid": event.uid,
        "etag": event.etag, "summary": event.summary,
        "description": event.description, "location": event.location,
        "start": event.start.isoformat(), "end": event.end.isoformat(),
        "end_inclusive": event.allday, "recurring": event.recurring,
        "recurrence_rule": event.recurpattern,
        "overrides": [
            {"recurrence_id": item.decoded("RECURRENCE-ID").isoformat(),
             "summary": str(item.get("SUMMARY", "")),
             "start": item.decoded("DTSTART").isoformat()}
            for item in components if "RECURRENCE-ID" in item
        ],
    }


def parse_times(args):
    if (args.start is None) != (args.end is None):
        raise ValueError("--start and --end must be supplied together")
    if args.start is None:
        if args.timezone is not None:
            raise ValueError("--timezone requires --start and --end")
        return None
    if (len(args.start) == 10) != (len(args.end) == 10):
        raise ValueError("Use either two all-day dates or two timestamps")
    if len(args.start) == 10 and len(args.end) == 10:
        if args.timezone:
            raise ValueError("All-day dates do not take --timezone")
        start, end = dt.date.fromisoformat(args.start), dt.date.fromisoformat(args.end)
        if end < start:
            raise ValueError("All-day --end is inclusive and must be on or after --start")
        return start, end
    if not args.timezone:
        raise ValueError("Timed edits require an IANA --timezone")
    zone = pytz.timezone(args.timezone)
    values = []
    for text in (args.start, args.end):
        value = dt.datetime.fromisoformat(text)
        # khal persists TZID wall times, which cannot preserve the selected DST fold.
        localized = zone.localize(value.replace(tzinfo=None), is_dst=None)
        if value.tzinfo is not None and value.utcoffset() != localized.utcoffset():
            raise ValueError("Timestamp offset does not match --timezone")
        values.append(localized)
    if values[1] <= values[0]:
        raise ValueError("Timed --end must be after --start")
    return values


def overlaps_range(event, start, end):
    if event.allday:
        # khal exposes an inclusive end date for all-day events.
        return event.start < end.date() and event.end >= start.date()
    return start <= event.start < end or event.start < start < event.end


def run(args):
    times = None
    if args.command == "edit":
        times = parse_times(args)
        if times is None and all(getattr(args, field) is None for field in ("summary", "description", "location", "rrule")):
            raise ValueError("Specify at least one edit")
    if args.command == "create":
        times = parse_times(args)
        if not args.summary.strip():
            raise ValueError("--summary must not be empty")
    conf = get_config(args.config)
    if args.command == "calendars":
        return [{"calendar": name, "readonly": cal["readonly"] or name == "lillianrusing@gmail.com",
                 "approval_required": name in ("Schedule", "Nate (Speedshop)")}
                for name, cal in conf["calendars"].items()]
    if args.calendar not in conf["calendars"]:
        raise ValueError("Unknown calendar; use calendars to discover exact names")
    if args.command in ("create", "edit", "delete"):
        if conf["calendars"][args.calendar]["readonly"] or args.calendar == "lillianrusing@gmail.com":
            raise ValueError("Calendar is read-only")
        if args.calendar in ("Schedule", "Nate (Speedshop)") and not args.allow_managed:
            raise ValueError("Calendar requires explicit user approval; then pass --allow-managed")
    collection = build_collection(conf, [args.calendar])
    if args.command == "events":
        start, end = dt.date.fromisoformat(args.start), dt.date.fromisoformat(args.end)
        if end <= start:
            raise ValueError("--to must be after --from (exclusive)")
        start, end = [dt.datetime.combine(day, dt.time.min) for day in (start, end)]
        zone = conf["locale"]["local_timezone"]
        events = [event for event in collection.get_floating(start, end)
                  if overlaps_range(event, start, end)]
        local_start, local_end = zone.localize(start), zone.localize(end)
        events += [event for event in collection.get_localized(local_start, local_end)
                   if overlaps_range(event, local_start, local_end)]
        return [event_data(event) for event in events]
    if args.command == "create":
        allday = type(times[0]) is dt.date
        # new_vevent localizes wall times itself, so timed values are handed over naive; an
        # all-day DTEND is exclusive on disk, while --end is inclusive like edit and show.
        start, end = (times[0], times[1] + dt.timedelta(days=1)) if allday else [value.replace(tzinfo=None) for value in times]
        event = collection.create_event_from_dict({
            "dtstart": start, "dtend": end, "summary": args.summary.strip(), "allday": allday,
            "timezone": None if allday else pytz.timezone(args.timezone),
            "description": args.description, "location": args.location,
        }, calendar_name=args.calendar)
        collection.insert(event, args.calendar)
        return event_data(collection.get_event(event.href, args.calendar))
    if not args.href or "/" in args.href or "\\" in args.href or args.href in (".", ".."):
        raise ValueError("--href must be an exact event filename from events, not a path")
    event = collection.get_event(args.href, args.calendar)
    if args.command == "show":
        return event_data(event)
    if event.uid != args.uid or event.etag != args.expect_etag:
        raise ValueError("Event changed: fetch show again and reconfirm the proposed change")
    expected_scope = "series" if event.recurring else "single"
    if args.scope != expected_scope:
        raise ValueError("Event requires --scope " + expected_scope)
    if args.command == "delete":
        collection.delete(event.href, event.etag, event.calendar)
        return {"deleted": True, "calendar": event.calendar, "href": event.href, "uid": event.uid}
    if times and event.recurring and event.allday != (type(times[0]) is dt.date):
        raise ValueError("Recurring series must retain their timed or all-day type")
    if args.rrule is not None:
        if not event.recurpattern or args.scope != "series":
            raise ValueError("--rrule requires an existing RRULE series")
        if not args.rrule or any(char in args.rrule for char in "\r\n:"):
            raise ValueError("Supply one nonempty RRULE value")
        rrulestr(args.rrule)
        rule = icalendar.vRecur.from_ical(args.rrule)
        if "FREQ" not in rule:
            raise ValueError("RRULE requires FREQ")
        event.update_rrule(rule)
    for field in ("summary", "description", "location"):
        value = getattr(args, field)
        if value is not None:
            getattr(event, "update_" + field)(value)
    if times:
        event.update_start_end(*times)
    event.increment_sequence()
    collection.update(event)
    return event_data(collection.get_event(event.href, event.calendar))


if __name__ == "__main__":
    try:
        print(json.dumps(run(parse_arguments()), ensure_ascii=False))
    except Exception as error:
        print(f"Calendar operation failed ({type(error).__name__}): {error}", file=sys.stderr)
        sys.exit(1)
