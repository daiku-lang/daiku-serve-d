#!/bin/sh
# Build serve-d and DCD, and create an archive with both. Requires LDC, dub, git and jq.
#
# Usage: build.sh directory
#
# Params:
#     directory = directory for all generated files. The archive has the name
#         `directory/serve-d-<version>-linux-x86_64.tar.xz`.
#
# serve-d and DCD have to use the same version of the symbols, so DCD is built from the commit in
# `dub.selections.json`.
set -eu
mkdir -p "$1"
directory=$(realpath "$1")
cd "$(dirname "$0")/../.."

dub build --compiler=ldc2 --build=prod

repository=$(jq -r '.versions.dcd.repository' dub.selections.json)
commit=$(jq -r '.versions.dcd.version' dub.selections.json)
dcd=$directory/DCD
[ -d "$dcd" ] || git clone --quiet "${repository#git+}" "$dcd"
git -C "$dcd" checkout --quiet "$commit"
for config in server client
do
    dub build --root="$dcd" --compiler=ldc2 --build=release --config=$config
done
(cd "$dcd/tests" && ./run_tests.sh)

# A tag of this repository is a release.
version=$(git describe --exact-match --tags --match 'v*-daiku.*' 2> /dev/null | sed 's/^v//')
if [ -z "$version" ]
then
    version=$(./serve-d --version 2>&1 | sed -n 's/^serve-d standalone v\([0-9.]*\).*/\1/p')-git-$(git rev-parse --short=7 HEAD)
fi

name=serve-d-$version
rm -rf "${directory:?}/$name"
mkdir -p "$directory/$name/bin"
cp serve-d "$dcd/bin/dcd-server" "$dcd/bin/dcd-client" "$directory/$name/bin/"
strip "$directory/$name"/bin/*
cp LICENSE "$directory/$name/LICENSE-serve-d.txt"
cp "$dcd/License.txt" "$directory/$name/LICENSE-DCD.txt"
archive=$directory/$name-linux-x86_64.tar.xz
tar cJf "$archive" -C "$directory" "$name"
echo "$archive"
