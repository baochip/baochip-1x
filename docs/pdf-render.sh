#!/bin/sh
# mdbook renderer wrapper for mdbook-pdf.
#
# mdbook-pdf always writes its output as `output.pdf` in the destination
# directory and has no option to change the filename (upstream issue #21).
# This wrapper runs mdbook-pdf and renames the result to `baochip-1x.pdf`.
#
# mdbook invokes this script with the book root as the working directory's
# parent (destination = book/pdf), passing the RenderContext JSON on stdin.
set -e

if ! command -v mdbook-pdf >/dev/null 2>&1; then
    # Matches `optional = true` in book.toml for CI runners that only build HTML.
    # Drain the RenderContext JSON so mdbook does not warn about a broken pipe.
    cat >/dev/null 2>&1 || true
    echo "mdbook-pdf not found; skipping PDF generation" >&2
    exit 0
fi

mdbook-pdf
mv output.pdf baochip-1x.pdf
