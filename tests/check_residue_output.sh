#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
/usr/bin/gfortran -g -fcheck=bounds -ffree-line-length-none \
    "$root"/SRC/{parameterModule,allocateParameters,initializeObjects,arraySearchRoutines,writeChemicalOutput}.f90 \
    "$root/tests/residue_output.f90" -o residue_output
./residue_output
python3 - <<'PY'
from pathlib import Path

header, units, *records = Path("daily.txt").read_text().splitlines()
residue = header.index("SOIL-RESIDUE")
surface = header.index("SURFACE-RESIDUE")
expected = [(11, 1, 4149.875), (11, 2, 1.25), (12, 1, 10753.25), (12, 2, 10000.)]
for record, (day, layer, mass) in zip(records, expected, strict=True):
    fields = record.split()
    assert (int(fields[2]), int(fields[4])) == (day, layer)
    assert float(fields[11]) == mass
    assert float(record[residue-2:surface-2]) == mass
    if layer == 1:
        assert float(fields[12]) == 517.625
PY
