#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
gfortran -O2 -ffree-line-length-none -fcheck=all -ffpe-trap=invalid,zero,overflow \
    "$root/SRC/parameterModule.f90" "$root/SRC/computePhosphorusMineralization.f90" \
    "$root/tests/phosphorus_mineralization.f90" -o check-phosphorus
./check-phosphorus
gfortran -O2 -ffree-line-length-none -fcheck=all -ffpe-trap=invalid,zero,overflow \
    "$root"/SRC/{parameterModule,allocateParameters,initializeObjects,computeNutrientMineralization}.f90 \
    "$root/tests/depleted_phosphorus.f90" -o check-depletion
./check-depletion
