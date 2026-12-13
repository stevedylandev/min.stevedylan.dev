BEGIN { n = 0; infence = 0; buf = "" }
{
    if (infence) {
        buf = buf $0 "\n"
        if ($0 ~ /^[ \t]*(```|~~~)/) {
            printf "%s", buf > (dir "/block-" n ".md")
            n++
            buf = ""
            infence = 0
        }
        next
    }
    if ($0 ~ /^[ \t]*(```|~~~)/) {
        if (buf != "") { printf "%s", buf > (dir "/block-" n ".md"); n++; buf = "" }
        infence = 1
        buf = $0 "\n"
        next
    }
    if ($0 == "") {
        if (buf != "") { printf "%s", buf > (dir "/block-" n ".md"); n++; buf = "" }
        next
    }
    buf = buf $0 "\n"
}
END {
    if (buf != "") { printf "%s", buf > (dir "/block-" n ".md"); n++ }
    print n
}
