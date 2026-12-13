BEGIN { justclosed = 0; inpre = 0 }
{
    if (/^<p><pre>/) sub(/^<p>/, "")
    if (/<\/pre>/) {
        print
        inpre = 0
        justclosed = 1
        prev = $0
        next
    }
    if (justclosed) {
        justclosed = 0
        if ($0 == "</p>") { prev = $0; next }
        if ($0 != "" && $0 !~ /^</) print "<p>" $0
        else print
        prev = $0
        next
    }
    if (/^<blockquote><p>.*<\/p><\/blockquote>$/) {
        body = substr($0, 13)
        sub(/<\/p><\/blockquote>$/, "</p>", body)
        print "<blockquote>"
        print body
        print "</blockquote>"
        prev = $0
        next
    }
    if (/^<p><details>$/) { sub(/^<p>/, ""); print; prev = $0; next }
    if (/^<\/summary><\/p>$/) { sub(/<\/p>$/, ""); print; prev = $0; next }
    if (/^<p><\/details><\/p>$/) { print "</details>"; prev = $0; next }
    if (/<pre>/) inpre = 1
    if (!inpre && $0 == "") { prev = $0; next }
    print
    prev = $0
}
