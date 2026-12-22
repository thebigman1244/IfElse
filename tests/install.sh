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
grep -q 'expert.*v3.0.0' <<< "$(/bin/bash "$root/install.sh" --list)"
grep -q 'frontier-compact.*v4.0.0' <<< "$(/bin/bash "$root/install.sh" --list)"
reject Usage unknown
mkdir ifelse-70gb
for model in frontier 70gb IfElse-70GB frontier-compact 70gb-compact IfElse-70GB-compact; do
    reject 'already exists' "$model" ../assets
done
rmdir ifelse-70gb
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
reject '24 GiB' 14gb
reject '56 GiB' expert
reject '1 GiB' frontier-compact ../assets
reject '300 GiB' frontier ../assets
reject '37 GiB' 32gb ../assets
reject '17 GiB' 14gb ../assets
reject '4 GiB' foundation ../assets
printf '%s\n' '#!/bin/sh' 'echo header' 'echo disk 99999999 1 40000000' > ../bin/df
reject '56 GiB' expert
reject 'part_aa' IfElse-32GB ../assets
printf '%s\n' '#!/bin/sh' 'echo header' 'echo disk 99999999 1 99999998' > ../bin/df
reject 'Missing Frontier' 70gb-compact ../assets
compact=ifelse-70gb-v4.0.0-macos-arm64-compact.tar.gz
echo broken > "../assets/$compact"
(cd ../assets && shasum -a 256 "$compact" > ARCHIVE_SHA256SUMS)
reject 'checksum list does not match' frontier-compact ../assets
printf '%s  %s\n' ad7623c2e3a957270a87585ff0e3e320cce1f23debd0c5461a70e4f95c445857 "$compact" > ../assets/ARCHIVE_SHA256SUMS
reject 'Archive checksum mismatch' IfElse-70GB-compact ../assets
reject 'part_aa' 14gb ../assets
reject 'part_aa' reasoning ../assets
reject 'part_aa' IfElse-14GB ../assets
touch ../assets/ifelse-14gb-v2.0.0-macos-arm64.tar.gz.part_aa
reject 'part_ab' 14gb ../assets
echo broken > ../assets/ifelse-3gb-v1.0.0-macos-arm64.tar.gz
reject 'checksum mismatch' 3gb ../assets
# Expert continues beyond az. Catch either a missing or an extra part.
archive=ifelse-32gb-v3.0.0-macos-arm64.tar.gz
for letter in {a..z}; do
    echo broken > "../assets/$archive.part_a$letter"
done
reject 'part_ba' expert ../assets
echo broken > "../assets/$archive.part_ba"
reject 'checksum mismatch' 32gb ../assets

# Capture the production URLs without downloading any archives.
cat > ../bin/curl <<'SCRIPT'
#!/bin/bash
while [[ $1 != -o ]]; do shift; done
echo broken > "$2"
echo "$3" >> urls
SCRIPT
chmod +x ../bin/curl
reject 'checksum mismatch' expert
for part in aa ab ac ad ae af ag ah ai aj ak al am an ao ap aq ar as at au av aw ax ay az ba; do
    echo "https://github.com/thebigman1244/IfElse/releases/download/v3.0.0/$archive.part_$part"
done > expected
diff -u expected urls
[[ ! -e ifelse-3gb && ! -e ifelse-14gb && ! -e ifelse-32gb ]]
echo 'Installer failure checks passed'
