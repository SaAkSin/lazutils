#!/bin/sh
# Compiles all units with the options of Arti Studio, and runs the tests.
# Set FPC to the compiler to choose another one.
set -e
cd "$(dirname "$0")/.."
. scripts/fpc.sh
OUT=build/tests
rm -rf "$OUT"
mkdir -p "$OUT"
# A program that uses every unit, so that none is forgotten
{
  echo 'program AllUnits;'
  echo 'uses'
  ls src/*.pas src/*.pp | sed 's|.*/||; s|\.[a-z]*$||; $!s|$|,|; $s|$|;|'
  echo 'begin'
  echo 'end.'
} > "$OUT/AllUnits.dpr"
compile -v0e "-FU$OUT" "-FE$OUT" "$OUT/AllUnits.dpr"
"$OUT/AllUnits"
compile -v0e -gl -Cr -Co "-FU$OUT" "-FE$OUT" tests/LazUtilsTests.dpr
"$OUT/LazUtilsTests"
