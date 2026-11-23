#!/usr/bin/env python3
"""Decode a Garmin FIT file into source-faithful research CSVs.

This script is read-only with respect to the FIT source. It deliberately emits
raw FIT record values alongside converted coordinates; it does not interpolate
or repair missing fields.
"""

import argparse
import csv
import hashlib
import json
import os
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

import fitdecode


def sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def value(fields, name):
    field = fields.get(name)
    return None if field is None else field.value


def raw_value(fields, name):
    field = fields.get(name)
    return None if field is None else field.raw_value


def text(value_):
    if value_ is None:
        return ""
    if isinstance(value_, datetime):
        return value_.isoformat()
    if isinstance(value_, (tuple, list)):
        return json.dumps(value_)
    return str(value_)


def semicircles_to_degrees(value_):
    return None if value_ is None else value_ * 180.0 / (2**31)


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

    message_counts = Counter()
    field_counts = defaultdict(Counter)
    field_units = defaultdict(dict)
    records = []
    devices = []
    summary_rows = []
    first_record_timestamp = None

    with fitdecode.FitReader(str(source), check_crc=fitdecode.CrcCheck.RAISE) as reader:
        for frame in reader:
            if not isinstance(frame, fitdecode.FitDataMessage):
                continue
            message_counts[frame.name] += 1
            fields = {field.name: field for field in frame.fields}
            for field in frame.fields:
                field_counts[frame.name][field.name] += 1
                field_units[frame.name][field.name] = field.units or ""

            if frame.name == "record":
                timestamp = value(fields, "timestamp")
                if first_record_timestamp is None:
                    first_record_timestamp = timestamp
                elapsed = None
                if timestamp is not None and first_record_timestamp is not None:
                    elapsed = (timestamp - first_record_timestamp).total_seconds()
                position_lat_raw = raw_value(fields, "position_lat")
                position_long_raw = raw_value(fields, "position_long")
                records.append({
                    "fit_record_index": len(records) + 1,
                    "timestamp_utc": text(timestamp),
                    "elapsed_from_first_record_seconds": elapsed,
                    "position_lat_semicircles": position_lat_raw,
                    "position_long_semicircles": position_long_raw,
                    "latitude_degrees": semicircles_to_degrees(position_lat_raw),
                    "longitude_degrees": semicircles_to_degrees(position_long_raw),
                    "distance_metres": value(fields, "distance"),
                    "speed_metres_per_second": value(fields, "speed"),
                    "enhanced_speed_metres_per_second": value(fields, "enhanced_speed"),
                    "altitude_metres": value(fields, "enhanced_altitude"),
                    "heart_rate_bpm": value(fields, "heart_rate"),
                    "cadence_rpm": value(fields, "cadence"),
                    "power_watts": value(fields, "power"),
                    "temperature_c": value(fields, "temperature"),
                })
            elif frame.name == "device_info":
                devices.append({
                    "timestamp_utc": text(value(fields, "timestamp")),
                    "device_index": text(value(fields, "device_index")),
                    "manufacturer": text(value(fields, "manufacturer")),
                    "garmin_product": text(value(fields, "garmin_product")),
                    "product": text(value(fields, "product")),
                    "serial_number": text(value(fields, "serial_number")),
                    "software_version": text(value(fields, "software_version")),
                    "source_type": text(value(fields, "source_type")),
                    "antplus_device_type": text(value(fields, "antplus_device_type")),
                    "local_device_type": text(value(fields, "local_device_type")),
                })
            elif frame.name in {"file_id", "session", "activity", "sport"}:
                for field in frame.fields:
                    if field.value is not None:
                        summary_rows.append({
                            "message": frame.name,
                            "field": field.name,
                            "value": text(field.value),
                            "raw_value": text(field.raw_value),
                            "units": field.units or "",
                        })

    with open(output / "fit_records.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(records[0]))
        writer.writeheader()
        writer.writerows(records)

    with open(output / "fit_message_field_inventory.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=["message", "message_count", "field", "field_count", "units"])
        writer.writeheader()
        for message in sorted(message_counts):
            for field in sorted(field_counts[message]):
                writer.writerow({
                    "message": message,
                    "message_count": message_counts[message],
                    "field": field,
                    "field_count": field_counts[message][field],
                    "units": field_units[message][field],
                })

    with open(output / "fit_devices.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(devices[0]))
        writer.writeheader()
        writer.writerows(devices)

    with open(output / "fit_summary_fields.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=["message", "field", "value", "raw_value", "units"])
        writer.writeheader()
        writer.writerows(summary_rows)

    source_identity = [{
        "source_path": str(source),
        "size_bytes": source.stat().st_size,
        "sha256": sha256(source),
        "decoder": "fitdecode",
        "decoder_version": getattr(fitdecode, "__version__", "unknown"),
        "crc_check": "RAISE",
        "record_count": len(records),
    }]
    with open(output / "fit_source_identity.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(source_identity[0]))
        writer.writeheader()
        writer.writerows(source_identity)

    content = sorted(path for path in output.iterdir() if path.is_file())
    with open(output / "decoder_manifest.csv", "w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, fieldnames=["path", "size_bytes", "sha256"])
        writer.writeheader()
        for path in content:
            writer.writerow({"path": path.name, "size_bytes": path.stat().st_size, "sha256": sha256(path)})


if __name__ == "__main__":
    main()
