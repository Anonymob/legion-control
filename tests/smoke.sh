#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
for f in bin/* install.sh; do bash -n "$f"; done
[[ $(bin/legion-profile list | wc -l) == 8 ]]
echo 'PASS syntax and eight profile entries'

[[ -x bin/legion-resources ]]
[[ -r config/resources.tsv ]]

[[ $(awk -F '\t' '!/^#/ && NF==3' \
    config/resources.tsv | wc -l) == 8 ]]

bin/legion-resources --help >/dev/null
bin/legion-resources policies >/dev/null

echo 'PASS resource manager and eight resource policies'
