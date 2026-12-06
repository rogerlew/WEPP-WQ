#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
gfortran -O2 -fcheck=all -ffree-line-length-none -ffpe-trap=invalid,zero,overflow \
    "$root/SRC/parameterModule.f90" "$root/SRC/computeNitrogenVolatilization.f90" \
    "$root/tests/nitrogen_partition.f90" -o partition
./partition
