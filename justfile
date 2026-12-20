# Site recipes. Run `just` to list them.
#
# Most pages are hand-written HTML. Some are generated: each `_templates/<name>.html` has one
# `<!-- <name> -->` line that `build-vendored` replaces with `_vendor/<name>/install-fragment.html`
# (copied in by `import-<name>`), writing `<name>/index.html`.
# Edit templates, never the generated pages; commit both.
#
# GENERATED FILES (never edit by hand): pagesaver/index.html
# They are committed on purpose; see "Generated pages" in docs/technical-summary.md.

# List available recipes
default:
    @just --list

# Copy pagesaver's install fragment into this repo (the only recipe that reads outside it)
import-pagesaver dist="../incubator20/browser/pagesaver/dist":
    mkdir -p _vendor/pagesaver
    cp {{ quote(dist) }}/install-fragment.html _vendor/pagesaver/

# Generate pages from _templates/ and _vendor/ (reads nothing outside this repo)
build-vendored:
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    for template in _templates/*.html; do
        name=$(basename "$template" .html)
        just _render "$template" > "$tmp"  # leave the page untouched if rendering fails
        mkdir -p "$name"
        cp "$tmp" "$name/index.html"
        echo "wrote $name/index.html"
    done

# Fail if a generated page is missing or out of date with its sources (changes nothing)
check-vendored:
    #!/usr/bin/env bash
    set -euo pipefail
    shopt -s nullglob
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    status=0
    for template in _templates/*.html; do
        page=$(basename "$template" .html)/index.html
        just _render "$template" > "$tmp"
        if [[ ! -f $page ]]; then
            echo "$page: missing (run 'just build-vendored')" >&2
            status=1
        elif ! diff -u "$page" "$tmp"; then
            echo "$page: out of date (run 'just build-vendored'; if you edited $page by hand," \
                "move that change into $template first, or it will be lost)" >&2
            status=1
        fi
    done
    exit $status

# Print the page generated from one template (used by build-vendored and check-vendored)
[private]
_render template:
    #!/usr/bin/env bash
    set -euo pipefail
    template={{ quote(template) }}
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
    awk -v f="$fragment" -v m="$marker" \
        '$0 == m { while ((r = (getline l < f)) > 0) print l; if (r < 0) exit 2; next } 1' \
        "$template"

# Serve the site at http://localhost:<port> (no Jekyll; Ctrl+C to stop)
serve port="8000":
    python3 -m http.server {{ port }}
