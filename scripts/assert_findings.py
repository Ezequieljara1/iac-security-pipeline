#!/usr/bin/env python3
"""Verifica que Checkov DETECTÓ los problemas esperados en la plantilla insegura.

Uso:
    python scripts/assert_findings.py checkov-insecure.json examples/insecure/expected_findings.txt

Código de salida:
    0 -> todos los checks esperados fallaron (el escáner detecta lo que debe)
    1 -> falta alguno (el escáner perdió cobertura) o la entrada es inválida
"""
import json
import sys
from pathlib import Path


def failed_ids(report):
    """Extrae los IDs de checks fallidos; admite salida de un solo framework o lista de ellos."""
    reports = report if isinstance(report, list) else [report]
    ids = set()
    for rep in reports:
        for check in rep.get("results", {}).get("failed_checks", []):
            ids.add(check["check_id"])
    return ids


def read_expected(path: Path):
    lines = [ln.strip() for ln in path.read_text(encoding="utf-8").splitlines()]
    return {ln for ln in lines if ln and not ln.startswith("#")}


def main(argv):
    if len(argv) != 3:
        print(__doc__)
        return 1
    report_path, expected_path = Path(argv[1]), Path(argv[2])
    try:
        found = failed_ids(json.loads(report_path.read_text(encoding="utf-8-sig")))
    except (OSError, ValueError, KeyError) as exc:
        print(f"ERROR: no se pudo leer el reporte de Checkov: {exc}")
        return 1

    expected = read_expected(expected_path)
    missing = sorted(expected - found)
    extra = sorted(found - expected)

    print(f"Checks esperados: {len(expected)} | detectados como fallidos: {len(found)}")
    if extra:
        print("Otros fallos detectados (informativo): " + ", ".join(extra))
    if missing:
        print("NO detectados (regresión de cobertura): " + ", ".join(missing))
        return 1
    print("OK: el escáner detecta todos los problemas sembrados en la plantilla insegura.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
