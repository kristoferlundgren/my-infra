#!/bin/sh -ex

cd "$(dirname "$0")"

bootstrap=$(mktemp)
trap 'rm -f "$bootstrap"' EXIT HUP INT TERM

if [ -f values.local.yaml ]; then
  awk -v local_values="values.local.yaml" '
    /# Add content of values.local.yaml/ { next }
    /# <values.local.yaml>/ {
      print "        valuesObject:"
      while ((getline line < local_values) > 0) {
        if (line ~ /^---([[:space:]]*(#.*)?)?$/ || line ~ /^\.\.\.([[:space:]]*(#.*)?)?$/) {
          continue
        }
        print "          " line
      }
      close(local_values)
      next
    }
    { print }
  ' bootstrap.yaml > "$bootstrap"
else
  sed \
    -e '/# Add content of values.local.yaml/d' \
    -e '/# <values.local.yaml>/d' \
    bootstrap.yaml > "$bootstrap"
fi

cat "$bootstrap"
kubectl apply --server-side -f dependencies/Namespace.yaml
kubectl apply --server-side -f dependencies/AppProject.yaml
kubectl apply --server-side --force-conflicts -f "$bootstrap"
