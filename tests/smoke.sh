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

[[ -x bin/legion-doctor ]]

bash -n bin/legion-doctor

bin/legion-doctor --help >/dev/null

if bin/legion-doctor invalid-command >/dev/null 2>&1; then
    echo 'FAIL invalid diagnostics command accepted'
    exit 1
fi

echo 'PASS diagnostics backend and command validation'
