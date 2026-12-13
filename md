#!/bin/sh
set -e
cd "$(dirname "$0")"

in=${1:-/dev/stdin}
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT

count=$(awk -v dir="$d" -f blocks.awk "$in")

i=0
while [ "$i" -lt "$count" ]; do
    markdown -f fencedcode -f -smarty "$d/block-$i.md" |
        awk -f normalize.awk |
        sed 's/^<pre><code class="\([a-zA-Z0-9._+-]*\)[^"]*"/<pre><code class="language-\1"/; s/ \/>$/>/; s/ \/><\/p>/><\/p>/'
    i=$((i + 1))
done
