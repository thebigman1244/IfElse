#!/bin/bash
# Install a pinned release in the current directory with macOS Bash 3.2.
set -euo pipefail
umask 077
export LC_ALL=C

die() { printf 'IfElse: %s\n' "$*" >&2; exit 1; }
usage='Usage: bash ifelse-install.sh MODEL [directory-with-downloaded-assets]
  foundation  (3gb)    v1.0.0    1.35 GB download     6 GiB free
  reasoning   (14gb)   v2.0.0    6.30 GB download    24 GiB free'
if [[ $# == 1 && ( $1 == --help || $1 == --list ) ]]; then
    printf '%s\n' "$usage"
    exit 0
fi
[[ $# -ge 1 && $# -le 2 ]] || die "$usage"
case "$1" in
    foundation|3gb|IfElse-3GB)
        bin=ifelse-3gb
        version=v1.0.0
        space=6
        expected=02dea22bbd8eb2ba6772dc5bc7997b750209a3866578db7faa1b4cd0580b53a7
        ;;
    reasoning|14gb|IfElse-14GB)
        bin=ifelse-14gb
        version=v2.0.0
        space=24
        expected=35937748cf8a487fb8ff0b99f3395313886d60fc74f8467f19e3073632a9e0e0
        ;;
    *) die "$usage" ;;
esac
name=$bin-$version-macos-arm64
archive=$name.tar.gz
base=https://github.com/thebigman1244/IfElse/releases/download/$version
[[ ! -e $bin && ! -L $bin ]] || die "$bin already exists. Choose another working directory."
for cmd in uname df awk mktemp curl shasum cat tar mv rm; do
    command -v "$cmd" >/dev/null || die "Missing command: $cmd"
done
[[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] ||
    die "Prebuilt releases require a native Apple silicon macOS terminal."
available=$(df -kP . | awk 'NR==2 {print $4}')
[[ $available =~ ^[0-9]+$ && $available -ge $((space * 1048576)) ]] ||
    die "Allow $space GiB free in the destination."
work=$(mktemp -d "./.ifelse-install.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 130' HUP INT TERM
assets=$work
if [[ $# == 2 ]]; then
    assets=$(CDPATH='' cd -- "$2" && pwd -P) || die "Cannot open asset directory."
fi

files=()
fetch() {
    local file=$1 path=$assets/$1
    if [[ $assets == "$work" ]]; then
        printf 'Downloading %s\n' "$file" >&2
        curl -q --proto '=https' -fL --retry 3 --connect-timeout 30 -# -o "$path" "$base/$file"
    fi
    [[ -f $path ]] || die "Missing $file"
    files+=("$path")
}

if [[ $bin == ifelse-3gb ]]; then
    fetch "$archive"
else
    for part in aa ab ac ad ae af ag ah ai aj ak al; do
        fetch "$archive.part_$part"
    done
fi

# Verify the entire ordered byte stream before handing it to tar.
printf 'Checking archive SHA-256…\n' >&2
digest=$(cat "${files[@]}" | shasum -a 256)
[[ ${digest%% *} == "$expected" ]] || die "Archive checksum mismatch. Check files against the release SHA256SUMS."
printf 'Extracting and checking installed files…\n' >&2
cat "${files[@]}" | tar -xzf - -C "$work"
(
    cd "$work/$name"
    shasum -a 256 -c SHA256SUMS
    unset IFELSE_CATALOG_PATH
    printf 'Checking known catalog answers…\n' >&2
    # --stats alone succeeds even with a missing shard.
    check() {
        local actual
        printf 'Testing module %s\n' "$1" >&2
        actual=$("./$bin" --catalog "$1" 42)
        [[ $actual == "module=$1 value=42 result=$2" ]] || die "Module $1 failed its known-answer test."
    }
    if [[ $bin == ifelse-3gb ]]; then
        check 0 17780631814432537083
        check 2381 9063905139166817947
    else
        check 0 9352074353943845371
        check 348 5468200734402644891
        check 696 7028951971823814299
        check 1044 15556485449880504059
        check 1391 3395318490233150203
        check 1738 1199739157395738203
        check 2085 557561674869718011
        check 2432 7471603691196057595
        check 2778 8095032558978075291
    fi
)
[[ ! -e $bin && ! -L $bin ]] || die "$bin appeared during installation."
mv "$work/$name" "./$bin"
printf 'Installed. Run ./%s/%s\n' "$bin" "$bin"
