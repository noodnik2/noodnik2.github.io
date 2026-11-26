# Site recipes. Run `just` to list them.
#
# Most pages are hand-written HTML. Some are generated: each `_templates/<name>.html` has a placeholder
# line that `build` replaces with a fragment copied into `_vendor/` (by an `import-*` recipe).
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
    template=_templates/pagesaver.html
    fragment=_vendor/pagesaver/install-fragment.html
    marker='<!-- pagesaver -->'
    count=$(grep -cxF "$marker" "$template" || true)
    if [[ $count != 1 ]]; then
        echo "$template: expected exactly one '$marker' line, found $count" >&2
        exit 1
    fi
    mkdir -p pagesaver
    awk -v f="$fragment" -v m="$marker" \
        '$0 == m { while ((getline l < f) > 0) print l; next } 1' \
        "$template" > pagesaver/index.html
    echo "wrote pagesaver/index.html"

# Rebuild, then fail if a generated page differs from what git has (staged, else committed)
check: build
    git diff --exit-code -- pagesaver/index.html

# Serve the site at http://localhost:<port> (no Jekyll; Ctrl+C to stop)
serve port="8000":
    python3 -m http.server {{ port }}
