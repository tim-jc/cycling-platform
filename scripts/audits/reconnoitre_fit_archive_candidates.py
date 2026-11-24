#!/usr/bin/env python3
"""Print lightweight FIT identity metadata for explicitly supplied files.

The script is read-only and does not retain record-level coordinates or distance
trajectories. It exists solely to support bounded archive reconnaissance.
"""

import argparse
import csv
import hashlib
import sys
from pathlib import Path

import fitdecode


def file_hash(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def field_value(message, name):
    try:
        field = message.get_field(name)
    except KeyError:
        field = None
    return None if field is None else field.value


def text(value):
    return "" if value is None else str(value)


def inspect(path):
    record_count = 0
    records_with_position = 0
    first_record_timestamp = None
    last_record_timestamp = None
    session = {}
    products = set()

    with fitdecode.FitReader(str(path), check_crc=fitdecode.CrcCheck.RAISE) as reader:
        for frame in reader:
            if not isinstance(frame, fitdecode.FitDataMessage):
                continue
            if frame.name == "record":
                record_count += 1
                timestamp = field_value(frame, "timestamp")
                if first_record_timestamp is None:
                    first_record_timestamp = timestamp
                last_record_timestamp = timestamp
                if (field_value(frame, "position_lat") is not None and
                        field_value(frame, "position_long") is not None):
                    records_with_position += 1
            elif frame.name == "session":
                for name in (
                    "start_time", "timestamp", "total_elapsed_time",
                    "total_timer_time", "total_distance", "sport", "sub_sport"
                ):
                    session[name] = field_value(frame, name)
            elif frame.name == "device_info":
                manufacturer = field_value(frame, "manufacturer")
                product = field_value(frame, "garmin_product") or field_value(frame, "product")
                source_type = field_value(frame, "source_type")
                if manufacturer is not None or product is not None:
                    products.add("/".join(map(text, (manufacturer, product, source_type))))

    return {
        "fit_path": str(path),
        "size_bytes": path.stat().st_size,
        "sha256": file_hash(path),
        "session_start": text(session.get("start_time")),
        "session_end": text(session.get("timestamp")),
        "first_record_timestamp": text(first_record_timestamp),
        "last_record_timestamp": text(last_record_timestamp),
        "total_elapsed_seconds": text(session.get("total_elapsed_time")),
        "total_timer_seconds": text(session.get("total_timer_time")),
        "total_distance_metres": text(session.get("total_distance")),
        "sport": text(session.get("sport")),
        "sub_sport": text(session.get("sub_sport")),
        "record_count": record_count,
        "records_with_position": records_with_position,
        "device_products": "|".join(sorted(products)),
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("fit_files", nargs="+")
    args = parser.parse_args()
    paths = [Path(item).expanduser().resolve(strict=True) for item in args.fit_files]
    rows = [inspect(path) for path in paths]
    writer = csv.DictWriter(sys.stdout, fieldnames=list(rows[0]))
    writer.writeheader()
    writer.writerows(rows)


if __name__ == "__main__":
    main()
