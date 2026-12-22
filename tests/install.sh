#!/bin/bash
# Exercise failure paths without fetching any release or changing the caller's files.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/ifelse-check.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
mkdir "test space" "assets" bin
cd "test space"

reject() {
    local message=$1
    shift
    if /bin/bash "$root/install.sh" "$@" >log 2>&1; then
        echo "Unexpected installation success: $*" >&2
        exit 1
    fi
    grep -F "$message" log >/dev/null || { cat log >&2; exit 1; }
    if compgen -G '.ifelse-install.*' >/dev/null; then
        echo "Temporary files left behind" >&2
        exit 1
    fi
}

grep -q foundation <<< "$(/bin/bash "$root/install.sh" --list)"
grep -q reasoning <<< "$(/bin/bash "$root/install.sh" --help)"
reject Usage
reject Usage 70gb
reject Usage 14gb ./extra unexpected
mkdir ifelse-3gb
echo intact > ifelse-3gb/keep
reject 'already exists' 3gb
reject 'already exists' foundation
reject 'already exists' IfElse-3GB
grep -q intact ifelse-3gb/keep
mv ifelse-3gb saved
ln -s missing ifelse-3gb
reject 'already exists' 3gb
unlink ifelse-3gb

# Keep negative tests portable and exercise both platform and disk checks.
export PATH="$work/bin:$PATH"
printf '%s\n' '#!/bin/sh' 'echo Linux' > ../bin/uname
chmod +x ../bin/uname
reject 'Apple silicon' 3gb ../assets
cat > ../bin/uname <<'SCRIPT'
#!/bin/sh
case "$1" in -s) echo Darwin;; -m) echo arm64;; esac
SCRIPT
printf '%s\n' '#!/bin/sh' 'echo header' 'echo disk 1 1 0' > ../bin/df
chmod +x ../bin/df
reject '24 GiB' 14gb ../assets
printf '%s\n' '#!/bin/sh' 'echo header' 'echo disk 99999999 1 99999998' > ../bin/df
reject 'part_aa' 14gb ../assets
reject 'part_aa' reasoning ../assets
reject 'part_aa' IfElse-14GB ../assets
touch ../assets/ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_aa
reject 'part_ab' 14gb ../assets
echo broken > ../assets/ifelse-3gb-v1.0.0-macos-arm64.tar.gz
reject 'checksum mismatch' 3gb ../assets
[[ ! -e ifelse-3gb && ! -e ifelse-14gb ]]
echo 'Installer failure checks passed'
