#!/bin/sh
# Replaces src with the LazUtils of a release of Lazarus.
# Usage: scripts/update.sh 4.8
# Then look at the changes with git diff, run tests/run.sh, and change the version in README.md.
set -e
if [ $# -ne 1 ]; then
  echo "Usage: $0 <version of Lazarus>" >&2
  exit 2
fi
VERSION=$1
cd "$(dirname "$0")/.."
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
trap 'exit 1' HUP INT TERM
curl -fsSL -o "$WORK/lazarus.tar.gz" "https://downloads.sourceforge.net/project/lazarus/Lazarus%20Zip%20_%20GZip/Lazarus%20$VERSION/lazarus-$VERSION-0.tar.gz"
tar xzf "$WORK/lazarus.tar.gz" -C "$WORK" lazarus/components/lazutils \
  lazarus/COPYING.LGPL.txt lazarus/COPYING.modifiedLGPL.txt
FROM=$WORK/lazarus/components/lazutils

# fpmake.pp and lazutils.pas only build the package for Lazarus.
rm "$FROM/fpmake.pp" "$FROM/lazutils.pas"
# These are under the GPL, without the exception for linking.
rm "$FROM/objectlists.pas" "$FROM/filereferencelist.pas"
if grep -lE 'GNU General Public License as' "$FROM"/*.pas "$FROM"/*.pp "$FROM"/*.inc; then
  echo "The units above are under the GPL too. Remove them in this script first." >&2
  exit 1
fi

# These use operators like +=, and Arti Studio compiles without -Sc, which allows them.
# The LGPL wants the date of a change in the file.
TODAY=$(date +%Y-%m-%d)
for unit in avglvltree lazfileutils lazutf8; do
  file=$FROM/$unit.pas
  if [ ! -f "$file" ]; then
    echo "$unit.pas is missing. Change this script first." >&2
    exit 1
  fi
  if grep -qi 'COPERATORS' "$file"; then
    echo "$unit.pas already has COPERATORS. Change this script first." >&2
    exit 1
  fi
  if [ "$(grep -c '^{$mode objfpc}' "$file")" -ne 1 ]; then
    echo "$unit.pas does not have exactly one line with {\$mode objfpc}. Change this script first." >&2
    exit 1
  fi
  awk -v today="$TODAY" '{ print }
    /^[{][$]mode objfpc[}]/ {
      print "{$COPERATORS ON} // Added for Arti Studio on " today ", which compiles without -Sc"
    }' "$file" > "$WORK/changed.pas"
  cp "$WORK/changed.pas" "$file"
done

rm -rf src
mkdir src
cp "$FROM"/*.pas "$FROM"/*.pp "$FROM"/*.inc src/
chmod 644 src/*
cp "$WORK/lazarus/COPYING.LGPL.txt" "$WORK/lazarus/COPYING.modifiedLGPL.txt" .
echo "src has the LazUtils of Lazarus $VERSION."
