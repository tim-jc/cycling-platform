#!/usr/bin/env python3
"""Decode bounded FIT evidence for three-way movement research.

The source FIT is read only. CRC failures are fatal. Missing fields remain
empty, and no observation is interpolated, repaired, reordered, or discarded.
"""

import argparse
import csv
import hashlib
import json
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

import fitdecode


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def value(fields, name):
    field = fields.get(name)
    return None if field is None else field.value


def raw_value(fields, name):
    field = fields.get(name)
    return None if field is None else field.raw_value


def text(item):
    if item is None:
        return ""
    if isinstance(item, datetime):
        return item.isoformat()
    if isinstance(item, (tuple, list)):
        return json.dumps(item)
    return str(item)


def degrees(semicircles):
    return None if semicircles is None else semicircles * 180.0 / (2**31)


def write_csv(path, rows, fields):
    with path.open("w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("fit_file")
    parser.add_argument("output_directory")
    args = parser.parse_args()

    source = Path(args.fit_file).expanduser().resolve(strict=True)
    output = Path(args.output_directory).expanduser()
    if output.exists():
        raise SystemExit(f"Refusing existing output directory: {output}")
    output.mkdir(parents=True)

    records, events, laps, summaries, devices = [], [], [], [], []
    counts, field_counts, units = Counter(), defaultdict(Counter), defaultdict(dict)
    first_timestamp = None

    with fitdecode.FitReader(str(source), check_crc=fitdecode.CrcCheck.RAISE) as reader:
        for frame in reader:
            if not isinstance(frame, fitdecode.FitDataMessage):
                continue
            counts[frame.name] += 1
            fields = {field.name: field for field in frame.fields}
            for field in frame.fields:
                field_counts[frame.name][field.name] += 1
                units[frame.name][field.name] = field.units or ""

            if frame.name == "record":
                timestamp = value(fields, "timestamp")
                if first_timestamp is None:
                    first_timestamp = timestamp
                elapsed = None if timestamp is None else (timestamp - first_timestamp).total_seconds()
                latitude_raw = raw_value(fields, "position_lat")
                longitude_raw = raw_value(fields, "position_long")
                records.append({
                    "fit_record_index": len(records) + 1,
                    "timestamp_utc": text(timestamp),
                    "elapsed_seconds": elapsed,
                    "latitude_degrees": degrees(latitude_raw),
                    "longitude_degrees": degrees(longitude_raw),
                    "distance_metres": value(fields, "distance"),
                    "speed_metres_per_second": value(fields, "speed"),
                    "enhanced_speed_metres_per_second": value(fields, "enhanced_speed"),
                })
            elif frame.name == "event":
                events.append({
                    "event_index": len(events) + 1,
                    "timestamp_utc": text(value(fields, "timestamp")),
                    "event": text(value(fields, "event")),
                    "event_type": text(value(fields, "event_type")),
                    "timer_trigger": text(value(fields, "timer_trigger")),
                    "event_group": text(value(fields, "event_group")),
                })
            elif frame.name == "lap":
                laps.append({
                    "lap_index": len(laps) + 1,
                    "start_time_utc": text(value(fields, "start_time")),
                    "timestamp_utc": text(value(fields, "timestamp")),
                    "total_elapsed_seconds": value(fields, "total_elapsed_time"),
                    "total_timer_seconds": value(fields, "total_timer_time"),
                    "total_distance_metres": value(fields, "total_distance"),
                    "average_speed_metres_per_second": value(fields, "avg_speed"),
                    "enhanced_average_speed_metres_per_second": value(fields, "enhanced_avg_speed"),
                    "maximum_speed_metres_per_second": value(fields, "max_speed"),
                    "enhanced_maximum_speed_metres_per_second": value(fields, "enhanced_max_speed"),
                })
            elif frame.name in {"file_id", "session", "activity", "sport"}:
                for field in frame.fields:
                    if field.value is not None:
                        summaries.append({
                            "message": frame.name, "field": field.name,
                            "value": text(field.value), "raw_value": text(field.raw_value),
                            "units": field.units or "",
                        })
            elif frame.name == "device_info":
                devices.append({
                    "timestamp_utc": text(value(fields, "timestamp")),
                    "device_index": text(value(fields, "device_index")),
                    "manufacturer": text(value(fields, "manufacturer")),
                    "product": text(value(fields, "garmin_product") or value(fields, "product")),
                    "source_type": text(value(fields, "source_type")),
                    "antplus_device_type": text(value(fields, "antplus_device_type")),
                    "local_device_type": text(value(fields, "local_device_type")),
                    "software_version": text(value(fields, "software_version")),
                })

    write_csv(output / "fit_records.csv", records, list(records[0]))
    write_csv(output / "fit_events.csv", events, list(events[0]))
    write_csv(output / "fit_laps.csv", laps, list(laps[0]))
    write_csv(output / "fit_summary_fields.csv", summaries, ["message", "field", "value", "raw_value", "units"])
    write_csv(output / "fit_devices.csv", devices, list(devices[0]))

    inventory = []
    for message in sorted(counts):
        for field in sorted(field_counts[message]):
            inventory.append({
                "message": message, "message_count": counts[message],
                "field": field, "field_count": field_counts[message][field],
                "units": units[message][field],
            })
    write_csv(output / "fit_message_field_inventory.csv", inventory,
              ["message", "message_count", "field", "field_count", "units"])

    identity = [{
        "source_path": str(source), "size_bytes": source.stat().st_size,
        "sha256": sha256(source), "decoder": "fitdecode",
        "decoder_version": getattr(fitdecode, "__version__", "unknown"),
        "crc_check": "RAISE", "record_count": len(records),
    }]
    write_csv(output / "fit_source_identity.csv", identity, list(identity[0]))

    files = sorted(path for path in output.iterdir() if path.is_file())
    manifest = [{"path": path.name, "size_bytes": path.stat().st_size, "sha256": sha256(path)}
                for path in files]
    write_csv(output / "decoder_manifest.csv", manifest, ["path", "size_bytes", "sha256"])


if __name__ == "__main__":
    main()
