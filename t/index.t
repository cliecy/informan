#!/bin/sh

# SPDX-License-Identifier: MIT

set -e -u

prog="${0%/*}/../informan"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
cat > "$tmpdir/info" <<'END'
#!/bin/sh
if [ "$1" = --all ]; then
    if [ "$2" = --index-search=missing ]; then
        echo 'lookup failed' >&2
        exit 1
    fi
    echo "File: test,  Node: Index for 'EILSEQ'"
    echo '* EILSEQ: Other. (line 3)'
    echo '* EILSEQ: Errors. (line 5)'
else
    echo 'File: test.info,  Node: Errors,  Up: Top'
    echo
    echo 'See EILSEQ below.'
    echo
    echo 'Definition of EILSEQ'
fi
END
chmod +x "$tmpdir/info"
echo 1..2
# shellcheck disable=SC2016
PATH="$tmpdir:$PATH" LESS=-R PAGER='echo "$LESS"; cat' prog="$prog" \
    script -e -q -c '"$prog" test EILSEQ' /dev/null < /dev/null > "$tmpdir/output"
grep -qF '+5g$-R' "$tmpdir/output"
grep -qF 'See EILSEQ below.' "$tmpdir/output"
echo ok 1

# shellcheck disable=SC2016
PATH="$tmpdir:$PATH" LESS=-R PAGER='echo "$LESS"; cat' prog="$prog" \
    script -e -q -c '"$prog" test missing' /dev/null < /dev/null > "$tmpdir/output"
if grep -qF 'lookup failed' "$tmpdir/output"; then
    exit 1
fi
grep -qF 'Definition of EILSEQ' "$tmpdir/output"
echo ok 2

# vim:ts=4 sts=4 sw=4 et ft=sh
