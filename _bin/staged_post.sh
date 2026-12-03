#!/bin/bash
# Publish a blog post from _drafts: check it, preview it locally,
# ask for approval, then commit + push to master and move the draft to
# _drafts/completed.  Run via `make post` (or `make post DRAFT=file.md`).
set -euo pipefail

STAGING=_drafts
DONE=$STAGING/completed
PORT=${PORT:-4000}
RUBY_BIN=/usr/local/opt/ruby/bin
export PATH=$RUBY_BIN:$PATH

cd "$(git rev-parse --show-toplevel)"

# ---- pick the draft -------------------------------------------------------
if [ -n "${DRAFT:-}" ]; then
    draft=$STAGING/$(basename "$DRAFT")
else
    drafts=()
    while IFS= read -r f; do drafts+=("$f"); done \
        < <(find "$STAGING" -maxdepth 1 -name '*.md' 2>/dev/null | sort)
    case ${#drafts[@]} in
        0) echo "No drafts in $STAGING."; exit 1 ;;
        1) draft=${drafts[0]} ;;
        *) echo "Several drafts in $STAGING; choose one with DRAFT=<file>:"
           printf '  %s\n' "${drafts[@]##*/}"; exit 1 ;;
    esac
fi
[ -f "$draft" ] || { echo "No such draft: $draft"; exit 1; }
name=$(basename "$draft")
case $name in *.md) ;; *) echo "Draft must be a .md file: $name"; exit 1 ;; esac

# The post is dated today; any date already on the draft's name is replaced.
title=${name%.md}
if [[ $title =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-(.+)$ ]]; then title=${BASH_REMATCH[1]}; fi
title=${title// /-}
today=$(date +%Y-%m-%d)
post=_posts/$today-$title.md
url="http://localhost:$PORT/blog/${today//-//}/$title/"

# ---- checks ---------------------------------------------------------------
if [ -e "$post" ]; then
    echo "$post already exists; not overwriting."; exit 1
fi
cp "$draft" "$post"

# [IMAGE FROM INTERNET ...] placeholders: fetch a free image from Wikimedia
# Commons into graphics/ (replace it later if you want a better one)
fetched=()
if grep -qi '\[IMAGE *FROM *\(THE *\)\{0,1\}INTERNET' "$post"; then
    echo "Finding images on Wikimedia Commons..."
    if ! out=$(python3 -I _bin/fetch_image.py "$post"); then
        rm -f "$post"; exit 1
    fi
    while IFS= read -r f; do [ -n "$f" ] && fetched+=("$f") && echo "  added $f"; done <<< "$out"
fi
discard() { rm -f "$post" ${fetched[@]+"${fetched[@]}"}; }

if grep -q '\[IMAGE' "$post"; then
    echo "$name still has an [IMAGE ...] placeholder:"
    grep -n '\[IMAGE' "$post"
    echo "Put that image in graphics/ and name it in the draft (or ask Claude to), then re-run."
    discard; exit 1
fi
# every /graphics/ file referenced must exist with exactly that spelling
# (macOS ignores case, GitHub Pages does not)
missing=0
for img in $(grep -o '/graphics/[^) "]*' "$post" | sort -u); do
    f=${img#/}
    if ! { git ls-files --error-unmatch "$f" >/dev/null 2>&1 \
           || ls "$(dirname "$f")" | grep -qxF "$(basename "$f")"; }; then
        echo "Missing image (check spelling/case): $f"; missing=1
    fi
done
[ $missing = 0 ] || { discard; exit 1; }

# ---- preview --------------------------------------------------------------
if [ ! -d vendor/bundle ]; then
    echo "Installing preview gems (one time; see README 'Previewing locally')..."
    wrap=$(mktemp -d)
    for c in clang clang++ cc c++; do
        printf '#!/bin/sh\nexec /usr/bin/%s -arch x86_64 "$@"\n' $c > "$wrap/$c"
        chmod +x "$wrap/$c"
    done
    bundle config set --local path vendor/bundle >/dev/null
    PATH=$wrap:$PATH bundle install --quiet
fi

site=$(mktemp -d)
log=$site.log
bundle exec jekyll serve --port "$PORT" -d "$site" >"$log" 2>&1 &
server=$!
cleanup() {
    kill $server 2>/dev/null || true
    wait $server 2>/dev/null || true
    rm -rf "$site" "$log"
}
trap cleanup EXIT

printf 'Building preview'
for _ in $(seq 1 60); do
    if curl -s -o /dev/null -w '%{http_code}' "$url" | grep -q 200; then break; fi
    if ! kill -0 $server 2>/dev/null; then echo; cat "$log"; discard; exit 1; fi
    printf '.'; sleep 1
done
echo
open "$url"
echo "Preview: $url"

# ---- approve --------------------------------------------------------------
while true; do
    read -r -p "Publish? [y]es / [e]dit / [n]o: " ans
    case $ans in
        y|Y) break ;;
        e|E) ${EDITOR:-vi} "$post"
             echo "Saved; Jekyll is rebuilding. Reload the page in your browser." ;;
        n|N) discard; echo "Not published. Draft left in $STAGING."; exit 0 ;;
    esac
done

# ---- publish --------------------------------------------------------------
git add "$post" ${fetched[@]+"${fetched[@]}"}
git commit -q -m "Add ${title//-/ } post"
git push -q origin HEAD:master
mkdir -p "$DONE"
mv "$draft" "$DONE/"
echo "Published $post ($(git log --oneline -1)); draft moved to $DONE/."
