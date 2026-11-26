# Site recipes. Run `just` to list them.
#
# Most pages are hand-written HTML. Some are generated: each `_templates/<name>.html` has one
# `<!-- <name> -->` line that `build` replaces with `_vendor/<name>/install-fragment.html`
# (copied in by `import-<name>`), writing `<name>/index.html`.
# Edit templates, never the generated pages; commit both.

# List available recipes
default:
    @just --list

# Copy pagesaver's install fragment into this repo (the only recipe that reads outside it)
import-pagesaver dist="../incubator20/browser/pagesaver/dist":
    mkdir -p _vendor/pagesaver
    cp {{ quote(dist) }}/install-fragment.html _vendor/pagesaver/

# Generate pages from _templates/ and _vendor/ (reads nothing outside this repo)
build:
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    for template in _templates/*.html; do
        name=$(basename "$template" .html)
        fragment=_vendor/$name/install-fragment.html
        marker="<!-- $name -->"
        if [[ ! -r $fragment ]]; then
            echo "$template: missing $fragment (run 'just import-$name')" >&2
            exit 1
        fi
        count=$(grep -cxF "$marker" "$template" || true)
        if [[ $count != 1 ]]; then
            echo "$template: expected exactly one '$marker' line, found $count" >&2
            exit 1
        fi
        mkdir -p "$name"
        awk -v f="$fragment" -v m="$marker" \
            '$0 == m { while ((r = (getline l < f)) > 0) print l; if (r < 0) exit 2; next } 1' \
            "$template" > "$name/index.html"
        echo "wrote $name/index.html"
    done

# Rebuild, then fail if a generated page is untracked or differs from what git has (staged, else committed)
check: build
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    for template in _templates/*.html; do
        page=$(basename "$template" .html)/index.html
        git ls-files --error-unmatch -- "$page" > /dev/null
        git diff --exit-code -- "$page"
    done

# Serve the site at http://localhost:<port> (no Jekyll; Ctrl+C to stop)
serve port="8000":
    python3 -m http.server {{ port }}
