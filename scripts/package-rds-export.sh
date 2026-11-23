#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Uso: $0 <bucket-de-artefatos> <regiao>" >&2
  exit 2
fi

ARTIFACT_BUCKET=$1
REGION=$2
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SOURCE_DIR="${SCRIPT_DIR}/../lambda/rds-export"
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

if [ -n "${PYTHON:-}" ]; then
  PYTHON_CMD=("$PYTHON")
elif command -v python3 >/dev/null 2>&1 && python3 -c 'import sys' >/dev/null 2>&1; then
  PYTHON_CMD=(python3)
elif command -v python >/dev/null 2>&1 && python -c 'import sys' >/dev/null 2>&1; then
  PYTHON_CMD=(python)
elif command -v py >/dev/null 2>&1 && py -3 -c 'import sys' >/dev/null 2>&1; then
  PYTHON_CMD=(py -3)
else
  echo "ERRO: Python 3 é necessário para empacotar a Lambda." >&2
  exit 1
fi

PACKAGE_DIR="${TEMP_DIR}/package"
ZIP_FILE="${TEMP_DIR}/rds-export.zip"
mkdir -p "$PACKAGE_DIR"

"${PYTHON_CMD[@]}" -m pip install \
  --disable-pip-version-check \
  --no-compile \
  --target "$PACKAGE_DIR" \
  -r "${SOURCE_DIR}/requirements.txt" >&2
cp "${SOURCE_DIR}/index.py" "$PACKAGE_DIR/index.py"

"${PYTHON_CMD[@]}" - "$PACKAGE_DIR" "$ZIP_FILE" <<'PY'
import pathlib
import sys
import zipfile

source = pathlib.Path(sys.argv[1])
destination = pathlib.Path(sys.argv[2])
with zipfile.ZipFile(destination, "w", zipfile.ZIP_DEFLATED) as archive:
    for path in source.rglob("*"):
        if path.is_file():
            archive.write(path, path.relative_to(source))
PY

CODE_HASH=$("${PYTHON_CMD[@]}" -c 'import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],"rb").read()).hexdigest()[:20])' "$ZIP_FILE")
CODE_KEY="lambda/rds-export-${CODE_HASH}.zip"
aws s3 cp "$ZIP_FILE" "s3://${ARTIFACT_BUCKET}/${CODE_KEY}" --region "$REGION"
printf '%s\n' "$CODE_KEY"
