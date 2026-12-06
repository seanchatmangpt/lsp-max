#!/usr/bin/env bash
set -uo pipefail

if ! command -v rustc >/dev/null; then echo "Missing rustc"; exit 1; fi
if ! command -v cargo >/dev/null; then echo "Missing cargo"; exit 1; fi
if ! command -v just >/dev/null; then echo "Missing just"; exit 1; fi
if ! command -v git >/dev/null; then echo "Missing git"; exit 1; fi

if [ ! -f justfile ] && [ ! -f Justfile ]; then echo "Missing justfile"; exit 1; fi

if [ ! -f AGENTS.md ]; then echo "Missing AGENTS.md"; exit 2; fi
loc=$(wc -l < AGENTS.md | awk '{print $1}')
if [ "$loc" -gt 200 ]; then echo "AGENTS_LOC > 200"; exit 1; fi

# \Sigma_closure \cap AGENTS.md = empty
if grep -Eqi "^(I am done|I have finished)" AGENTS.md; then
  echo "Closure prose found in AGENTS.md"
  exit 1
fi

# release/lsif receipts in R_B
if [ ! -f receipts/v26.6.28-release.receipt.json ] || { [ ! -f receipts/v26.6.28-lsif.receipt.json ] && [ ! -f receipts/v26.6.28-lsif.lsif ]; }; then
  echo "release/lsif receipts missing in R_B"
  exit 1
fi

unknown=0
violations=0
LSIF_RECEIPT=receipts/v26.6.28-lsif.receipt.json
LSIF_NAME=$(basename "$LSIF_RECEIPT")

if [ -f "$LSIF_RECEIPT" ]; then
  v=$(grep -c -- "$LSIF_NAME" "$LSIF_RECEIPT"); [ $? -le 1 ] || { v=UNKNOWN; unknown=1; }
  echo "LSIFReceiptSelfReference=$v"
  case "$v" in UNKNOWN) ;; 0) ;; *) violations=1 ;; esac
  if [ -d crates ]; then
    v=$(find crates -name '*.rs' -newer "$LSIF_RECEIPT" 2>/dev/null | wc -l | awk '{print $1}')
    echo "StaleLSIF=$v"
    [ "$v" -eq 0 ] || violations=1
  else
    echo "StaleLSIF=UNKNOWN"; unknown=1
  fi
else
  echo "LSIFReceiptSelfReference=UNKNOWN"; unknown=1
  echo "StaleLSIF=UNKNOWN"; unknown=1
fi

if [ -d crates ]; then
  v=$(find crates -name Cargo.toml -exec grep -il oxigraph {} + 2>/dev/null | wc -l | awk '{print $1}')
  echo "OxigraphHotPath=$v"
  [ "$v" -eq 0 ] || violations=1
else
  echo "OxigraphHotPath=UNKNOWN"; unknown=1
fi

if [ -d receipts ]; then
  v=$(find receipts -maxdepth 1 -name '*publish*' 2>/dev/null | wc -l | awk '{print $1}')
  echo "CratesPublishExecuted=$v"
else
  echo "CratesPublishExecuted=UNKNOWN"; unknown=1
fi

[ "$violations" -eq 0 ] || { echo "doctor: threshold violation"; exit 1; }
[ "$unknown" -eq 0 ] || exit 3
exit 0
