# min.stevedylan.dev

A minimal version of my main site [stevedylan.dev](https://stevedylan.dev) that serves as a zero javascript alternative. Everything is built with a single bash script and gnu core utils, `awk`, `jq`, and discount's `markdown`.

### Structure

```
min.stevedylan.dev/
├── build.sh            # site generator (./build.sh)
├── md                  # markdown to HTML helper used by build.sh
├── blocks.awk          # splits markdown into blocks
├── normalize.awk       # cleans up the HTML discount emits
├── src/
│   ├── index.html      # home page
│   ├── main.css        # global styles
│   ├── pages/          # markdown pages
│   ├── posts/          # markdown posts (<YYYY-MM-DD>-<slug>.md)
│   ├── data/           # JSON rendered as pages (projects, birds)
│   ├── badges/         # 88x31 badges shown in the footer
│   ├── audio/          # sound clips
│   ├── favicons/       # favicon images
│   ├── projects/       # project screenshots
│   ├── edc-images/     # everyday carry photos
│   ├── blog-images/    # images used in posts/pages
│   └── ...             # fonts, icons, and other static files
└── build/              # generated output (gitignored)
```

## License

[MIT](LICENSE)
