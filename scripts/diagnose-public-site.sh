#!/usr/bin/env bash
set -euo pipefail

public_url="https://dinopeng.com/sporttech/"
source_repo_url="https://github.com/doublemoreart-dotcom/sporttech.git"

repo_root="$(git rev-parse --show-toplevel)"
source_output="${repo_root}/../../outputs/github-pages/sporttech/index.html"
tmp_dir="${TMPDIR:-/tmp}"
source_raw_file="${tmp_dir}/sporttech-source-layout.tsx"
source_pages_raw_file="${tmp_dir}/sporttech-source-gh-pages.html"
live_file="${tmp_dir}/sporttech-live.html"

require_marker() {
  local file="$1"
  local marker="$2"
  local label="$3"

  if grep -qF "${marker}" "${file}"; then
    printf '  ✓ %s\n' "${label}"
  else
    printf '  ✗ %s\n' "${label}"
    printf '    missing marker: %s\n' "${marker}"
    return 1
  fi
}

check_html() {
  local label="$1"
  local file="$2"
  local failed=0

  echo "${label}"
  require_marker "${file}" "<title>運動X科技預算小幫手</title>" "current browser title" || failed=1
  require_marker "${file}" "sporttech-menu-icon.png" "menu/preload icon asset" || failed=1
  require_marker "${file}" "href=\"#sports\"" "sport section nav anchor" || failed=1
  require_marker "${file}" "運動項目預算表" "sport budget section" || failed=1
  require_marker "${file}" "G-K8SEFVT51N" "Google Analytics id" || failed=1
  echo

  return "${failed}"
}

cd "${repo_root}"

echo "SportTech public deployment status"
echo "  Source repo: ${source_repo_url}"
echo "  Published:   gh-pages"
echo "  Public URL:  ${public_url}"
echo

source_head="$(git rev-parse HEAD)"
source_remote="$(git ls-remote "${source_repo_url}" main | awk '{print $1}')"
source_pages_remote="$(git ls-remote "${source_repo_url}" gh-pages | awk '{print $1}')"

echo "Refs"
echo "  Local source HEAD: ${source_head}"
echo "  Remote source main: ${source_remote:-unresolved}"
echo "  Remote source gh-pages: ${source_pages_remote:-unresolved}"
echo

if [[ "${source_remote}" != "${source_head}" ]]; then
  echo "Source repo is not pushed to GitHub yet."
  echo "Run the source Git push flow first, then re-run npm run status:public."
  exit 1
fi

if [[ ! -f "${source_output}" ]]; then
  echo "Missing local static output: ${source_output}" >&2
  echo "Run npm run sync first." >&2
  exit 1
fi

curl -fsSL "https://raw.githubusercontent.com/doublemoreart-dotcom/sporttech/${source_remote}/app/layout.tsx" -o "${source_raw_file}"
if [[ -n "${source_pages_remote}" ]]; then
  curl -fsSL "https://raw.githubusercontent.com/doublemoreart-dotcom/sporttech/${source_pages_remote}/index.html" -o "${source_pages_raw_file}"
else
  echo "Missing remote gh-pages branch for ${source_repo_url}" >&2
  exit 1
fi
curl -fsSL "${public_url}?verify=${source_pages_remote}" -o "${live_file}"

source_failed=0
source_pages_failed=0
live_failed=0

echo "Source repo raw metadata"
require_marker "${source_raw_file}" 'title: "運動X科技預算小幫手"' "source metadata title" || source_failed=1
echo

check_html "Local generated static output" "${source_output}" || source_failed=1
check_html "Source repo gh-pages /index.html" "${source_pages_raw_file}" || source_pages_failed=1
check_html "Live public URL" "${live_file}" || live_failed=1

if [[ "${source_pages_failed}" -ne 0 ]]; then
  echo "Diagnosis: source main is current, but sporttech gh-pages is stale."
  echo "Next: with explicit approval, run npm run deploy:pages (publishes the live site), wait for GitHub Pages to finish, then re-run npm run status:public."
  exit 1
fi

if [[ "${live_failed}" -ne 0 ]] || ! cmp -s "${source_pages_raw_file}" "${live_file}"; then
  echo "Diagnosis: gh-pages is current, but the live site does not match it yet."
  echo "Next: wait for GitHub Pages/CDN cache, then run npm run verify:public again."
  exit 1
fi

if [[ "${source_failed}" -ne 0 ]]; then
  echo "Diagnosis: local generated output is stale or source metadata is incomplete."
  echo "Next: run npm run sync and commit/push the source repo again if output changed."
  exit 1
fi

if ! cmp -s "${source_output}" "${source_pages_raw_file}"; then
  echo "Diagnosis: live URL matches gh-pages, but the local static output differs from the published page."
  echo "This can be font or build metadata only; compare the visible content first."
  echo "Next: review the local output. Publish with npm run deploy:pages only after explicit approval."
  exit 0
fi

echo "Diagnosis: source main, gh-pages, and live URL are all current."
