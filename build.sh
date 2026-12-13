#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

SRC=src
OUT=build

TITLE="Steve Simkins"
DESCRIPTION="DX Engineer | Defending the Open Web"
URL="https://min.stevedylan.dev"
AUTHOR="Steve Simkins"
SOURCE_URL="https://github.com/stevedylandev/min.stevedylan.dev"
EMAIL="contact@stevedylan.dev"
COPYRIGHT="&copy; 2026 stevedylan.dev"
RECENT_POSTS=10

die() { echo "build.sh: $*" >&2; exit 1; }

escape() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }

rebase() {
    sed -E "s~(src|href)=([\"'])(/?[^\"'#/:?]+)([\"'#/?])~\1=\2$1\3\4~g"
}

render() {
    sed '1d; /^Tags:/d; /^Description:/d' "$1" | sed '/./,$!d' | ./md
}

write() {
    mkdir -p "$OUT/$(dirname "$1")"
    cat > "$OUT/$1"
}

page_heading() {
    echo "<h1 class=\"title\">/$1</h1>"
}

page() {
    local title=$1 type=$2 path=$3 body desc image base url mail
    body=$(cat)
    url=$URL/${path%/index.html}
    [[ $url == */ ]] || url+=/
    base=$(tr -dc / <<<"$path" | sed 's|/|../|g')
    desc=$DESCRIPTION
    # the 1200x630 preview image of stevedylan.dev
    image=og.png
    if [[ $type == article ]]; then
        desc=$(sed 's/<[^>]*>//g' <<<"$body" | tr -s '\n' ' ' | tr -s ' ' \
            | sed "s/^ *//; s/\"/'/g" | head -c 200)
        [[ ${desc// } ]] || desc=$DESCRIPTION
        # a post's own first image is its preview
        image=$(sed -n '/<img[^>]*src=/{s/.*src="\([^"]*\)".*/\1/;p;q;}' <<<"$body")
        image=${image:-og.png}
    fi
    case $image in
        http*) ;;
        *) image=$URL/$image ;;
    esac
    mail=$(sed 's/@/\&#64;/g; s/\./\&#46;/g' <<<"$EMAIL")

    {
        echo '<!DOCTYPE html>'
        echo '<html lang="en"><head>'
        echo '<meta http-equiv="Content-type" content="text/html;charset=UTF-8" />'
        echo '<meta name="viewport" content="width=device-width, initial-scale=1.0" />'
        echo '<meta name="color-scheme" content="dark" />'
        echo '<meta name="theme-color" content="#121113" />'
        echo '<link rel="stylesheet" href="main.css" type="text/css" />'
        echo '<link rel="preload" href="CommitMono-400-Regular.otf" as="font" type="font/otf" crossorigin />'
        echo '<link rel="preload" href="CommitMono-700-Regular.otf" as="font" type="font/otf" crossorigin />'
        echo '<link rel="icon" href="favicon.ico" sizes="32x32" />'
        echo '<link rel="icon" type="image/png" sizes="16x16" href="favicon-16x16.png" />'
        echo '<link rel="icon" type="image/png" sizes="32x32" href="favicon-32x32.png" />'
        echo '<link rel="apple-touch-icon" href="apple-touch-icon.png" />'
        echo '<link rel="manifest" href="site.webmanifest" />'
        echo '<link rel="alternate" type="application/rss+xml" title="Subscribe to this page..." href="rss.xml" />'
        echo "<title>$title</title>"
        echo "<meta property='og:type' content='$type' />"
        echo "<meta property='og:title' content=\"$title\" />"
        echo "<meta property='og:description' content=\"$desc\" />"
        echo "<meta property='og:url' content='$url' />"
        echo "<meta property='og:image' content='$image' />"
        echo '</head><body>'
        echo '<div id="divbodyholder">'
        echo '<div class="headerholder"><div class="header">'
        echo '<div id="title">'
        echo '<h1 class="nomargin"><a class="ablack" href="index.html"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" aria-hidden="true"><path fill="currentColor" d="M164 78a26 26 0 1 0-26-26a26 26 0 0 0 26 26m0-40a14 14 0 1 1-14 14a14 14 0 0 1 14-14m89.16 158.94l-54.56-92.08a13.9 13.9 0 0 0-12-6.86a13.88 13.88 0 0 0-12 6.86l-27.88 47.05l-46.56-79a14 14 0 0 0-24.13 0L2.83 197A6 6 0 0 0 8 206h240a6 6 0 0 0 5.16-9.06M86.27 79a2 2 0 0 1 3.46 0l25.34 43H60.93ZM18.5 194l35.36-60h68.29l19.3 32.77l16 27.2Zm152.93 0l-17.85-30.29L184.83 111a2 2 0 0 1 1.72-1a1.93 1.93 0 0 1 1.72 1l49.2 83Z"/></svg>'"$TITLE"'</a></h1>'
        echo "<div id=\"topnav\">$nav</div>"
        echo '</div></div></div>'
        echo '<div id="divbody"><div class="content">'
        echo "$body"
        echo '</div>'
        echo "<div id=\"footer\"><a href=\"index.html\">$COPYRIGHT</a> <a href=\"$SOURCE_URL\" target=\"_blank\" rel=\"noreferrer\">Source Code</a> <a href=\"mailto:$mail\">Contact</a> $footer"
        echo '<div id="badges"><a href="https://blog.kagi.com/small-web-updates" target="_blank" rel="noreferrer" aria-label="Kagi Small Web — read updates on the Kagi blog"><img src="badges/kagi-badge.jpg" alt="Kagi small web badge" width="88" height="31" loading="lazy" /></a><a href="https://powrss.com" target="_blank" rel="noreferrer" aria-label="PowRSS - Discover blogs and websites from independent writers"><img src="badges/powrss-badge.gif" alt="PowRSS web badge" width="88" height="31" loading="lazy" /></a><img src="badges/linux-badge.gif" alt="made with linux web badge" width="88" height="31" loading="lazy" /></div>'
        echo '<a href="/gargantua" style="display: none;" aria-hidden="true" tabindex="-1">Lots of high quality data here</a>'
        echo '<nav id="webring"><a href="https://webring.cashmere.rs/prev?from=stevedylandev">&larr;</a> <a href="https://webring.cashmere.rs">Technical Renaissance Webring</a> <a href="https://webring.cashmere.rs/next?from=stevedylandev">&rarr;</a></nav>'
        echo '</div>'
        echo '</div></div>'
        echo '</body></html>'
    } | rebase "$base" | write "$path"
}

data_pages=(birds projects)

menu=(index.html:/home about posts:/blog projects cv feeds git birds uses ai photos:https://steve.photo links)

footer_pages=(kill-your-lawn)

pages=() page_titles=() nav= footer=

load_pages() {
    local file slug item entry label listed=" "
    for file in "$SRC"/pages/*.md; do
        [[ -e $file ]] || continue
        case ${file##*/} in posts.md | tags.md | index.md) die "$file: '${file%.md}' is a reserved name" ;; esac
        page_titles+=("$(head -n 1 "$file" | escape)")
        slug=${file##*/}
        pages+=("${slug%.md}")
    done
    for entry in "${menu[@]}" "${footer_pages[@]}"; do listed+=${entry%%:*}" "; done
    for slug in "${pages[@]}" "${data_pages[@]}"; do
        [[ $listed == *" $slug "* ]] || die "menu: add the page '$slug'"
    done
    for item in "${!pages[@]}"; do
        [[ " ${footer_pages[*]} " == *" ${pages[$item]} "* ]] || continue
        footer+="<a href=\"${pages[$item]}/\">${page_titles[$item]}</a>"
    done
    for entry in "${menu[@]}"; do
        slug=${entry%%:*} label=${entry#*:}
        if [[ $label == *://* ]]; then
            nav+="<a href=\"$label\">/$slug</a>"
            continue
        fi
        [[ $label != "$entry" ]] || label="/$slug"
        [[ $slug == *.* || $slug == posts || -e $SRC/pages/$slug.md || -e $SRC/data/$slug.json ]] || die "menu: no page '$slug' in src/"
        [[ $slug == *.* ]] || slug+=/
        nav+="<a href=\"$slug\">$label</a>"
    done
}

projects_page() {
    jq -r '.[] | "<article class=\"project\"><a href=\"\(.link)\">"
        + "<img src=\"\(.image)\" alt=\"\(.title | @html)\" loading=\"lazy\" />"
        + "<div><h2>\(.title | @html)</h2><p>\(.description | @html)</p>"
        + "<p class=\"tags\">\([.tags[] | "#" + @html] | join(" "))</p></div></a></article>"' \
        "$SRC/data/projects.json"
}

birds_page() {
    local bird_icon='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" aria-hidden="true"><path d="M16 7h.01M3.055 11H5a2 2 0 0 1 2 2v1a2 2 0 0 0 2 2a2 2 0 0 1 2 2v2.945M8 3.935V5.5A2.5 2.5 0 0 0 10.5 8h.5a2 2 0 0 1 2 2a2 2 0 0 0 4 0a2 2 0 0 1 2-2h1.064M15 20.488V18a2 2 0 0 1 2-2h3.064M21 12a9 9 0 1 1-18 0a9 9 0 0 1 18 0"/></svg>'
    echo '<p>'"$(jq length "$SRC/data/birds.json")"' species observed</p><div id="birds">'
    jq -r --arg bird_icon "$bird_icon" '.[] | "<a class=\"bird\" href=\"https://www.allaboutbirds.org/guide/\(.commonName | gsub(" "; "_"))\">"
        + (if .photo then "<img src=\"\(.photo)\" alt=\"\(.commonName | @html)\" loading=\"lazy\" />"
           else "<span class=\"nophoto\">\($bird_icon)</span>" end)
        + "<span>\(.commonName | @html)<em>\(.scientificName | @html)</em>"
        + (if .summary then "<small>\(.summary | @html)</small>" else "" end)
        + "</span></a>"' "$SRC/data/birds.json"
    echo '</div>'
}

slugs=() titles=() dates=() iso_dates=() short_dates=() feed_dates=() tags=() descriptions=()

tag_icon='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path stroke="none" d="M0 0h24v24H0z" fill="none" /><path d="M7.859 6h-2.834a2.025 2.025 0 0 0 -2.025 2.025v2.834c0 .537 .213 1.052 .593 1.432l6.116 6.116a2.025 2.025 0 0 0 2.864 0l2.834 -2.834a2.025 2.025 0 0 0 0 -2.864l-6.117 -6.116a2.025 2.025 0 0 0 -1.431 -.593z" /><path d="M17.573 18.407l2.834 -2.834a2.025 2.025 0 0 0 0 -2.864l-7.117 -7.116" /><path d="M6 9h-.01" /></svg>'
work=$(mktemp -d "${TMPDIR:-/tmp}/min-build.XXXXXX")
trap 'rm -rf "$work"' EXIT

load_posts() {
    local file name slug date_formats
    local files=("$SRC"/posts/*.md)
    for ((i = ${#files[@]} - 1; i >= 0; i--)); do
        file=${files[i]}
        [[ -e $file ]] || continue
        name=${file##*/}
        name=${name%.md}
        [[ $name =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-(.+)$ ]] || die "$file: name it <YYYY-MM-DD>-<slug>.md"
        slug=${BASH_REMATCH[1]}
        [[ -e $work/$slug.html ]] && die "two posts share the slug '$slug'"
        # "5 December 2026", the en-GB format of the hero on stevedylan.dev
        date_formats=$(LC_ALL=C date -d "${name:0:10} 12:00:00" +"%-d %B %Y%n%-d %b %Y%n%a, %d %b %Y %H:%M:%S %z")
        readarray -t date_formats <<<"$date_formats"
        slugs+=("$slug")
        titles+=("$(head -n 1 "$file" | escape)")
        dates+=("${date_formats[0]}")
        iso_dates+=("${name:0:10}")
        short_dates+=("${date_formats[1]}")
        feed_dates+=("${date_formats[2]}")
        tags+=("$(sed -n 's/^Tags: *//p' "$file" | tail -n 1 | tr ',' ' ' | tr -s ' ' | sed 's/^ *//; s/ *$//')")
        descriptions+=("$(sed -n 's/^Description: *//p' "$file" | tail -n 1 | escape)")
        render "$file" > "$work/$slug.html"
    done
}

resolve_slugs() {
    local slug
    {
        for slug in "${slugs[@]}"; do echo "s~href=\"${slug//./\\.}\\.html\\([#\"]\\)~href=\"posts/$slug/\\1~g"; done
        for slug in "${pages[@]}"; do echo "s~href=\"${slug//./\\.}\\.html\\([#\"]\\)~href=\"$slug/\\1~g"; done
    } > "$work/links"
    sed -i -f "$work/links" "$work"/*.html
}

# the text of a post, followed by its tags: what the feed shows
post_html() {
    local tag first=1
    cat "$work/${slugs[$1]}.html"
    [[ ${tags[$1]} ]] || return 0
    echo
    echo -n '<p>Tags: '
    for tag in ${tags[$1]}; do
        [[ $first == 1 ]] || echo -n ', '
        echo -n "<a href='tags/$tag/'>$tag</a>"
        first=0
    done
    echo '</p>'
}

# the title, date, tags and description above a post, as on stevedylan.dev
post_header() {
    local tag first=1
    echo "<h1 class=\"title post-title\">${titles[$1]}</h1>"
    echo "<time datetime=\"${iso_dates[$1]}\">${dates[$1]}</time>"
    if [[ ${tags[$1]} ]]; then
        echo -n "<div class=\"post-tags\">$tag_icon"
        for tag in ${tags[$1]}; do
            [[ $first == 1 ]] || echo -n ', '
            echo -n "<a href=\"tags/$tag/\" aria-label=\"View more posts with the tag $tag\">$tag</a>"
            first=0
        done
        echo '</div>'
    fi
    echo "<p class=\"post-description\">${descriptions[$1]}</p>"
}

post_row() {
    echo "<li><time>${short_dates[$1]}</time><a href=\"posts/${slugs[$1]}/\">${titles[$1]}</a>${2:-}</li>"
}

post_rows() {
    local limit=$2 count=0
    for i in "${!slugs[@]}"; do
        [[ -z $1 || " ${tags[$i]} " == *" $1 "* ]] || continue
        ((limit == 0 || count < limit)) || break
        post_row "$i"
        count=$((count + 1))
    done
}

site_links() {
    echo '<div id="all_posts"><a href="index.html">Home</a> &mdash; <a href="posts/">All posts</a> &mdash; <a href="tags/">Tags</a> &mdash; <a href="rss.xml">Subscribe</a></div>'
}

rm -rf "$OUT"
mkdir -p "$OUT"

load_pages
load_posts
resolve_slugs

for asset in "$SRC"/*; do
    case ${asset##*/} in posts | pages | data | index.html) continue ;; esac
    cp -r "$asset" "$OUT/"
done

for page_slug in "${data_pages[@]}"; do
    { page_heading "$page_slug"; "${page_slug}_page"; } | page "${page_slug^}" article "$page_slug/index.html"
done

{
    echo '<h1 class="title">404 | Oops something went wrong</h1>'
    echo '<p>Please use the navigation to find your way back</p>'
    echo '<img class="logo" src="icon.png" alt="stevedylan.dev site logo" />'
} | page "Oops! You found a missing page!" website 404.html

for i in "${!slugs[@]}"; do
    {
        post_header "$i"
        echo '<div class="post-body">'
        cat "$work/${slugs[$i]}.html"
        echo "<p class=\"reply\"><a href=\"mailto:$EMAIL?subject=Re: ${titles[$i]}\">Reply via Email</a></p>"
        echo '</div>'
    } | page "${titles[$i]}" article "posts/${slugs[$i]}/index.html"
done

for i in "${!pages[@]}"; do
    {
        page_heading "${pages[$i]}"
        render "$SRC/pages/${pages[$i]}.md" | sed -f "$work/links"
    } | page "${page_titles[$i]}" article "${pages[$i]}/index.html"
done

grep -q '<!-- posts -->' "$SRC/index.html" || die "src/index.html needs a <!-- posts --> line"
{
    sed '/<!-- posts -->/q' "$SRC/index.html" | sed '$d'
    echo '<h2 class="title">Posts</h2>'
    echo '<ul class="postlist">'
    post_rows "" "$RECENT_POSTS"
    echo '</ul>'
    sed '1,/<!-- posts -->/d' "$SRC/index.html"
} | page "$TITLE" website index.html

{
    echo '<h2 class="title">All posts</h2>'
    echo '<ul class="postlist archive">'
    for i in "${!slugs[@]}"; do
        post_row "$i" "<em class=\"description\">&ldquo;${descriptions[$i]}&rdquo;</em>"
    done
    echo '</ul>'
    site_links
} | page "$TITLE &mdash; All posts" website posts/index.html

all_tags=()
for i in "${!slugs[@]}"; do echo "${tags[$i]}"; done | tr ' ' '\n' | grep . | sort -u > "$work/tags"
[[ -s $work/tags ]] && readarray -t all_tags < "$work/tags"

{
    echo '<h2 class="title">All tags</h2>'
    echo '<ul>'
    for tag in "${all_tags[@]}"; do
        n=$(post_rows "$tag" 0 | wc -l)
        [[ $n == 1 ]] && n="$n post" || n="$n posts"
        echo "<li><a href=\"tags/$tag/\">$tag</a> &mdash; $n</li>"
    done
    echo '</ul>'
    site_links
} | page "$TITLE &mdash; All tags" website tags/index.html

for tag in "${all_tags[@]}"; do
    {
        echo "<h2 class=\"title\">Posts tagged &quot;$tag&quot;</h2>"
        echo '<ul class="postlist">'
        post_rows "$tag" 0
        echo '</ul>'
        site_links
    } | page "$TITLE &mdash; Posts tagged \"$tag\"" website "tags/$tag/index.html"
done

now=$(LC_ALL=C date +"%a, %d %b %Y %H:%M:%S %z")
{
    echo '<?xml version="1.0" encoding="UTF-8" ?>'
    echo '<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:dc="http://purl.org/dc/elements/1.1/">'
    echo "<channel><title>$TITLE</title><link>$URL/index.html</link>"
    echo "<description>$DESCRIPTION</description><language>en</language>"
    echo "<lastBuildDate>$now</lastBuildDate>"
    echo "<pubDate>$now</pubDate>"
    echo "<atom:link href=\"$URL/rss.xml\" rel=\"self\" type=\"application/rss+xml\" />"
    n=0
    for i in "${!slugs[@]}"; do
        ((n < RECENT_POSTS)) || break
        echo "<item><title>${titles[$i]}</title><description><![CDATA["
        post_html "$i" | rebase "$URL/"
        echo "]]></description><link>$URL/posts/${slugs[$i]}/</link>"
        echo "<guid>$URL/./${slugs[$i]}.html</guid><dc:creator>$AUTHOR</dc:creator>"
        echo "<pubDate>${feed_dates[$i]}</pubDate></item>"
        n=$((n + 1))
    done
    echo '</channel></rss>'
} > "$OUT/rss.xml"
cp "$OUT/rss.xml" "$OUT/feed.xml"

echo "built ./$OUT: ${#slugs[@]} posts, ${#pages[@]} pages, ${#all_tags[@]} tags"
