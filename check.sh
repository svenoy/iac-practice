#!/usr/bin/env bash
set -e

DIR="${1:-modules/network}"
cd "$DIR"

echo "== 1. fmt =="
terraform fmt -check -diff -recursive

echo "== 2. validate =="
terraform init -backend=false -input=false >/dev/null
terraform validate

echo "== 3. tflint =="
tflint --init >/dev/null
tflint

echo "== 4. checkov =="
checkov -d .

echo "== 5. test =="
terraform test

echo "All checks passed."