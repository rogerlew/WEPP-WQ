#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
gfortran -O2 -fcheck=all -ffree-line-length-none -ffpe-trap=invalid,zero,overflow \
    "$root"/SRC/{parameterModule,allocateParameters,initializeObjects,computeNutrientMineralization}.f90 \
    "$root/tests/stable_organic_n.f90" -o inventory
./inventory
