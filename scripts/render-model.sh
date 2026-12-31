#!/usr/bin/env bash
# Render the four docs/reference/ documents (the model, KERNEL, the language, FOLD) to PDFs with resolved citations.
#
# Statements and terms are pandoc fenced divs, `::: {.definition #id …}`;
# scripts/model-blocks.lua numbers them and generates the cross-reference lines
# and the Terms glossary. packages/www/src/lib/remark-model-blocks.ts is the
# docs-site counterpart.
#
# The ```grammar fragments of the grammar page are rendered by
# scripts/grammar-blocks.lua from _build/grammar.json, which the script
# regenerates first; packages/www/src/lib/remark-grammar.ts is its counterpart.
#
# Citations use pandoc's syntax, `[@key, §3, p. 176]`, resolved against
# bibliography/references.bib. Math is `$...$` / `$$...$$`. The same source renders on
# the docs site (packages/www) through remark-math, rehype-katex and
# rehype-citation, so this script is only the offline, paginated view.
#
# Runs inside the flake devshell (pandoc and typst come from there):
#   nix develop -c scripts/render-model.sh
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/_build/reference"
mkdir -p "$out"

# typst reads a figure's SVG through a path rooted at the directory pandoc runs
# in, so run from the repo root.
cd "$root"

# The PDF renders the grammar fragments from _build/grammar.json, so the parse
# can never be stale against the documents this loop reads.
bun "$root/scripts/grammar-register.ts"

# The id links between documents (spec architecture, "A link between documents
# names an id") resolve against the index of
# _build/id-links.json through scripts/id-links.lua.
bun "$root/scripts/id-links.ts" >/dev/null

# The model and the language are one PDF each, of their pages in the order of the
# site's sidebar.
# The pages go to pandoc as copies under $out/<name>/docs/reference/, where
# grammar-blocks.lua still finds the grammar page's register entry by its
# path. A page after the first loses its front matter, since pandoc keeps the
# title of the last one, and opens with its title as a level-1 heading
# instead. The References headings leave the pages and one ends the last page,
# where citeproc puts the bibliography. The Terms section that ends a page of the
# model leaves it too: model-blocks.lua puts one glossary before the references.
pages=()
collect_pages() {
  local dir=$out/$1 page copy title
  shift
  rm -rf "$dir"
  mkdir -p "$dir/docs/reference"
  pages=()
  for page in "$@"; do
    copy="$dir/$page"
    if [ ${#pages[@]} -eq 0 ]; then
      sed '/^## Terms$/,$d; /^## References$/d' "$page" > "$copy"
    else
      title=$(sed -n '2,/^---$/s/^title: //p' "$page")
      { printf '# %s\n' "$title"; awk 'NR == 1 && /^---$/ { skip = 1; next } skip && /^---$/ { skip = 0; next } !skip' "$page" | sed '/^## Terms$/,$d; /^## References$/d'; } > "$copy"
    fi
    pages+=("$copy")
  done
  printf '\n## References\n' >> "${pages[-1]}"
}

render() {
  local name=$1
  shift
  pandoc "$@" \
    --from markdown+wikilinks_title_after_pipe \
    --lua-filter "$root/scripts/id-links.lua" \
    --lua-filter "$root/scripts/model-blocks.lua" \
    --lua-filter "$root/scripts/grammar-blocks.lua" \
    --citeproc \
    --bibliography "$root/bibliography/references.bib" \
    --csl "$root/bibliography/chicago-notes-bibliography.csl" \
    --pdf-engine typst \
    --include-in-header "$root/scripts/typst-compat.typ" \
    --variable mainfont="Libertinus Serif" \
    --metadata link-citations=true \
    --output "$out/$name.pdf"
  echo "$out/$name.pdf"
}

collect_pages model docs/reference/MODEL.md docs/reference/MODEL-PROGRAMS.md docs/reference/MODEL-WRITES.md
render model "${pages[@]}" --metadata title=Model
render kernel "$root/docs/reference/KERNEL.md"
collect_pages language docs/reference/BELOCH.md docs/reference/BELOCH-NAMES.md docs/reference/BELOCH-OPERANDS.md docs/reference/BELOCH-WRITES.md docs/reference/BELOCH-CONSTRUCTIONS.md docs/reference/BELOCH-ANNOTATIONS.md docs/reference/BELOCH-ERRORS.md docs/reference/BELOCH-GRAMMAR.md
render beloch "${pages[@]}"
render fold "$root/docs/reference/FOLD.md"
