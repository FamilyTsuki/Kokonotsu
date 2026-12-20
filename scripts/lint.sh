#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

dart_packages="
packages/core
packages/blocks/tasks
packages/blocks/milestones
packages/blocks/journal
packages/blocks/links
packages/sync
packages/client
packages/actions
tools/cli
tools/mcp
server
"

echo "Formatage"
dart format --output=none --set-exit-if-changed packages tools server apps/kokonotsu/lib apps/kokonotsu/test

for package in $dart_packages; do
  echo "Analyse de $package"
  (cd "$package" && dart analyze --fatal-infos)
done

echo "Analyse de apps/kokonotsu"
(cd apps/kokonotsu && flutter analyze --fatal-infos)
