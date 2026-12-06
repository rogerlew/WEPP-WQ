#!/usr/bin/env bash
set -eu
export PATH="/usr/bin:/bin:$PATH"
root=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
/usr/bin/gfortran -fcheck=bounds -ffree-line-length-none "$root"/SRC/{parameterModule,allocateParameters,initializeObjects,checkChemicalSimulationHealth,repairChemicalSimulation}.f90 "$root/tests/profile.f90" -o profile
for scenario in valid single deepest adjacent first-ofe donor; do
    ./profile "$scenario"
    echo "$scenario exit 0"
done
for entry in 'duplicate|OFE 2, layer 2: bottomDepth must increase' 'upper-conflict|OFE 2, layer 1: bottomDepth disagrees' 'conflict|OFE 2, layer 2: bottomDepth disagrees' 'unrecoverable|OFE 2, layer 4: nonpositive' 'missing-donor|OFE 2, layer 4: soilCarbon has no lower layer' 'invalid-index|Invalid chemistry profile OFE 3'; do
    scenario=${entry%%|*}
    status=0
    ./profile "$scenario" > output 2>&1 || status=$?
    test "$status" = 1
    grep -F "${entry#*|}" output
    echo "$scenario exit $status"
done
