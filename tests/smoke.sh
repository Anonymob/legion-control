#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
for f in bin/* install.sh; do bash -n "$f"; done
[[ $(bin/legion-profile list | wc -l) == 8 ]]
echo 'PASS syntax and eight profile entries'
