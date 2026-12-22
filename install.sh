#!/bin/bash
# Install a pinned release in the current directory with macOS Bash 3.2.
set -euo pipefail
umask 077
export LC_ALL=C

die() { printf 'IfElse: %s\n' "$*" >&2; exit 1; }
frontier_install() {
    local selector=$1 mode bin archive_name space offline_space base pin cmd
    # work and stage stay in scope for the exit trap after this function returns.
    local assets archive_path checksum_path expected digest
    local available actual
    case "$selector" in
        frontier-compact|70gb-compact|IfElse-70GB-compact)
            mode=compact
            bin=ifelse-70gb
            archive_name=ifelse-70gb-v4.0.0-macos-arm64-compact.tar.gz
            pin=ad7623c2e3a957270a87585ff0e3e320cce1f23debd0c5461a70e4f95c445857
            space=1
            offline_space=1
            ;;
        frontier|70gb|IfElse-70GB)
            mode=source
            bin=ifelse-70gb
            archive_name=ifelse-70gb-v4.0.0-source-generator.tar.gz
            pin=2a4c782c3af0db73792d8b9dbf85506fe037a814d8e53de537cb9c14754dd337
            space=300
            offline_space=300
            ;;
        *) die "$usage" ;;
    esac
    base=https://github.com/thebigman1244/IfElse/releases/download/v4.0.0
    [[ ! -e $bin && ! -L $bin ]] || die "$bin already exists. Choose another working directory."
    for cmd in uname df awk mktemp curl shasum cat tar mv rm grep; do
        command -v "$cmd" >/dev/null || die "Missing command: $cmd"
    done
    if [[ $mode == source ]]; then
        for cmd in make c++ cc ld ln; do
            command -v "$cmd" >/dev/null || die "Missing command for Frontier source build: $cmd"
        done
    fi
    [[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] ||
        die "IfElse-70GB requires a native Apple silicon macOS terminal."
    if [[ $# -ge 2 ]]; then
        space=$offline_space
    fi
    available=$(df -kP . | awk 'NR==2 {print $4}')
    [[ $available =~ ^[0-9]+$ && $available -ge $((space * 1048576)) ]] ||
        die "Allow $space GiB free in the destination."
    work=$(mktemp -d "./.ifelse-install.XXXXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    trap 'exit 130' HUP INT TERM
    assets=$work
    if [[ $# -ge 2 ]]; then
        assets=$(CDPATH='' cd -- "$2" && pwd -P) || die "Cannot open asset directory."
    fi
    if [[ $assets == "$work" ]]; then
        printf 'Downloading %s\n' "$archive_name" >&2
        curl -q --proto '=https' -fL --retry 3 --connect-timeout 30 -# \
            -o "$work/$archive_name" "$base/$archive_name"
        curl -q --proto '=https' -fL --retry 3 --connect-timeout 30 -# \
            -o "$work/ARCHIVE_SHA256SUMS" "$base/ARCHIVE_SHA256SUMS"
        archive_path=$work/$archive_name
        checksum_path=$work/ARCHIVE_SHA256SUMS
    else
        archive_path=$assets/$archive_name
        checksum_path=$assets/ARCHIVE_SHA256SUMS
    fi
    [[ -f $archive_path && -f $checksum_path ]] || die "Missing Frontier release assets."
    expected=$(awk -v name="$archive_name" '$2 == name {print $1}' "$checksum_path")
    [[ -n $expected ]] || die "Archive checksum is missing from ARCHIVE_SHA256SUMS."
    [[ $expected == "$pin" ]] || die "Frontier checksum list does not match v4.0.0."
    digest=$(shasum -a 256 < "$archive_path")
    [[ ${digest%% *} == "$expected" ]] || die "Archive checksum mismatch."
    cat "$archive_path" | tar -xzf - -C "$work"
    stage=$work/${archive_name%.tar.gz}
    [[ -d $stage ]] || die "Frontier archive has an unexpected layout."
    unset IFELSE_CATALOG_PATH
    (cd "$stage" && shasum -a 256 -c SHA256SUMS >/dev/null)
    if [[ $mode == compact ]]; then
        (
            cd "$stage"
            grep -qx catalog_mode=compact-stub <<< "$(./ifelse-70gb --stats)"
            [[ $(./ifelse-70gb --version) == "IfElse-70GB 4.0.0"* ]]
            test "$(./ifelse-70gb --calc '(8+4)*2')" = 24
        )
    else
        # Keep completed work when interrupted. Only the final move publishes it.
        printf 'Full Frontier build in %s. This can take hours.\n' "$stage" >&2
        trap 'echo "Build retained in $stage. See docs/BUILD70.md for recovery." >&2' EXIT
        (
            cd "$stage"
            unset IFELSE70_TARGET_BYTES IFELSE70_RULES IFELSE70_BRANCHES IFELSE70_OPERATIONS
            unset IFELSE70_SEED IFELSE70_SHARDS
            make -f Makefile70 build70/generate
            tools/generate70.sh
            printf 'Verifying 8,588 generated source files…\n' >&2
            awk '$2 ~ /^generated70\/cpp\/module_[0-9]+\.cpp$/ {print; n++} END {exit n!=8588}' \
                benchmarks70/source_manifest.txt | shasum -a 256 -c - >/dev/null
            IFELSE_BUILD_JOBS=${IFELSE_BUILD_JOBS:-2} \
            IFELSE_CATALOG_BATCH_SIZE=${IFELSE_CATALOG_BATCH_SIZE:-32} \
                make -f Makefile70 full
            ln -s build70/ifelse-70gb ifelse-70gb
            ln -s build70/shards shards
            grep -qx catalog_modules=8588 <<< "$(./ifelse-70gb --stats)"
            actual=$(./ifelse-70gb --catalog 0 42)
            [[ $actual == 'module=0 value=42 result=16070563979273024272' ]] || die "Frontier module 0 failed."
            actual=$(./ifelse-70gb --catalog 8587 42)
            [[ $actual == 'module=8587 value=42 result=14760324720400994514' ]] || die "Frontier last module failed."
        )
    fi
    [[ ! -e $bin && ! -L $bin ]] || die "$bin appeared during installation."
    mv "$stage" "./$bin"
    trap 'rm -rf -- "$work"' EXIT
    if [[ $mode == compact ]]; then
        printf 'Installed compact Frontier. Run ./%s/ifelse-70gb\n' "$bin"
        printf 'The complete catalog requires the frontier source selector.\n'
    else
        printf 'Installed complete Frontier source build. Run ./%s/ifelse-70gb\n' "$bin"
    fi
}

usage='Usage: bash ifelse-install.sh MODEL [directory-with-downloaded-assets]
  foundation  (3gb)    v1.0.0    1.35 GB download     6 GiB online  /   4 GiB offline
  reasoning   (14gb)   v2.0.0    6.30 GB download    24 GiB online  /  17 GiB offline
  expert      (32gb)   v3.0.0   14.40 GB download    56 GiB online  /  37 GiB offline
  frontier-compact     v4.0.0     479 KB download     1 GiB online  /   1 GiB offline
  frontier    (70gb)   v4.0.0    local source build 300 GiB online  / 300 GiB offline
Space is additional free disk in the destination.'
if [[ $# == 1 && ( $1 == --help || $1 == --list ) ]]; then
    printf '%s\n' "$usage"
    exit 0
fi
[[ $# -ge 1 && $# -le 2 ]] || die "$usage"
case "$1" in
    frontier|70gb|IfElse-70GB|frontier-compact|70gb-compact|IfElse-70GB-compact)
        frontier_install "$@"
        exit 0
        ;;
esac
case "$1" in
    foundation|3gb|IfElse-3GB)
        bin=ifelse-3gb
        version=v1.0.0
        space=6
        offline_space=4
        expected=02dea22bbd8eb2ba6772dc5bc7997b750209a3866578db7faa1b4cd0580b53a7
        ;;
    reasoning|14gb|IfElse-14GB)
        bin=ifelse-14gb
        version=v2.0.0
        space=24
        offline_space=17
        expected=35937748cf8a487fb8ff0b99f3395313886d60fc74f8467f19e3073632a9e0e0
        ;;
    expert|32gb|IfElse-32GB)
        bin=ifelse-32gb
        version=v3.0.0
        space=56
        offline_space=37
        expected=5526bedc9f46076e405ee276c63bcb250cd27e3d5665fc618b9f2eecbf8475c4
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
# Existing parts stream directly into tar. Only the installed files need space.
if [[ $# == 2 ]]; then
    space=$offline_space
fi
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
elif [[ $bin == ifelse-14gb ]]; then
    for part in aa ab ac ad ae af ag ah ai aj ak al; do
        fetch "$archive.part_$part"
    done
else
    for part in a{a..z} ba; do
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
    elif [[ $bin == ifelse-14gb ]]; then
        check 0 9352074353943845371
        check 348 5468200734402644891
        check 696 7028951971823814299
        check 1044 15556485449880504059
        check 1391 3395318490233150203
        check 1738 1199739157395738203
        check 2085 557561674869718011
        check 2432 7471603691196057595
        check 2778 8095032558978075291
    else
        check 0 15277269984667974139
        check 397 2976066263758727067
        check 794 9839163573037500827
        check 1191 17701226529825385371
        check 1588 6920388839477218939
        check 1985 12800151407671111291
        check 2382 18177677103420869211
        check 2779 7854051220313860699
        check 3176 14240259728829941339
        check 3573 1667007194486040187
        check 3970 4241962190669126267
        check 4367 9950572021760793211
        check 4764 90556999369268891
        check 5161 13939044309650939547
        check 5558 872162737349860091
        check 5955 15709294233693559547
        check 6351 4027025897891310203
    fi
)
[[ ! -e $bin && ! -L $bin ]] || die "$bin appeared during installation."
mv "$work/$name" "./$bin"
printf 'Installed. Run ./%s/%s\n' "$bin" "$bin"
