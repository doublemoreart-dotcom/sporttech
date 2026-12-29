#!/usr/bin/env bash
set -euo pipefail

public_url="https://dinopeng.com/sporttech/"
source_repo_url="https://github.com/doublemoreart-dotcom/sporttech.git"
raw_base_url="https://raw.githubusercontent.com/doublemoreart-dotcom/sporttech"
expected_ref=""
retry_attempts="${VERIFY_PUBLIC_RETRIES:-5}"
retry_delay="${VERIFY_PUBLIC_RETRY_DELAY:-6}"

for arg in "$@"; do
  case "${arg}" in
    --ref=*)
      expected_ref="${arg#*=}"
      ;;
    -h|--help)
      cat <<'HELP'
Usage:
  npm run verify:public
  npm run verify:public -- --ref=<gh-pages-commit>

Purpose:
  Verify that the public SportTech page is served from the current
  doublemoreart-dotcom/sporttech gh-pages commit.

Checks:
  1. Read the current remote gh-pages commit.
  2. Fetch index.html from that exact commit.
  3. Fetch https://dinopeng.com/sporttech/ with a cache-busting query string.
  4. Require GA, sport table, sorting, favicon, and OG image markers.
  5. Require the live HTML to be identical to the published HTML, retrying
     briefly while GitHub Pages or its CDN cache is still stale.

Environment:
  VERIFY_PUBLIC_RETRIES sets live-check attempts. Default: 5.
  VERIFY_PUBLIC_RETRY_DELAY sets seconds between attempts. Default: 6.
HELP
      exit 0
      ;;
    *)
      echo "Unknown option: ${arg}" >&2
      exit 1
      ;;
  esac
done

require_marker() {
  local file="$1"
  local marker="$2"
  local label="$3"

  if ! grep -qF "${marker}" "${file}"; then
    echo "Missing ${label}: ${marker}" >&2
    return 1
  fi
}

require_html_markers() {
  local file="$1"
  local failed=0

  require_marker "${file}" "G-K8SEFVT51N" "Google Analytics id" || failed=1
  require_marker "${file}" "googletagmanager.com/gtag/js?id=G-K8SEFVT51N" "Google tag script" || failed=1
  require_marker "${file}" "<title>運動X科技預算小幫手</title>" "current browser title" || failed=1
  require_marker "${file}" "sporttech-menu-icon.png" "menu/preload icon asset" || failed=1
  require_marker "${file}" "運動項目預算表" "sport budget table title" || failed=1
  require_marker "${file}" "data-sport-sort" "sport table sorting hook" || failed=1
  require_marker "${file}" "href=\"#sports\"" "sports anchor" || failed=1
  require_marker "${file}" "assets/favicon.ico" "favicon link" || failed=1
  require_marker "${file}" "assets/og-image.png" "social image link" || failed=1

  return "${failed}"
}

work_dir="$(mktemp -d)"
trap 'rm -rf "${work_dir}"' EXIT
raw_file="${work_dir}/published.html"
live_file="${work_dir}/live.html"

echo "Checking public SportTech deployment"
echo "  Public URL: ${public_url}"
echo "  Source:     ${source_repo_url} (gh-pages)"

remote_ref="$(git ls-remote "${source_repo_url}" refs/heads/gh-pages | awk '{print $1}')"
if [[ -z "${remote_ref}" ]]; then
  echo "Unable to resolve the remote gh-pages commit." >&2
  exit 1
fi
echo "  Remote gh-pages: ${remote_ref}"

if [[ -n "${expected_ref}" && "${remote_ref}" != "${expected_ref}"* ]]; then
  echo "Remote gh-pages does not match expected ref." >&2
  echo "  Expected: ${expected_ref}" >&2
  echo "  Actual:   ${remote_ref}" >&2
  exit 1
fi

curl -fsSL "${raw_base_url}/${remote_ref}/index.html" -o "${raw_file}"
echo "  Published HTML bytes: $(wc -c < "${raw_file}" | tr -d ' ')"
require_html_markers "${raw_file}"

attempt=1
while [[ "${attempt}" -le "${retry_attempts}" ]]; do
  if curl -fsSL "${public_url}?verify=${remote_ref}-${attempt}" -o "${live_file}"; then
    echo "  Live HTML bytes: $(wc -c < "${live_file}" | tr -d ' ') (attempt ${attempt}/${retry_attempts})"
    if cmp -s "${raw_file}" "${live_file}"; then
      echo
      echo "Public SportTech deployment verified."
      exit 0
    fi
  else
    echo "  Live page could not be read (attempt ${attempt}/${retry_attempts})"
  fi

  if [[ "${attempt}" -lt "${retry_attempts}" ]]; then
    echo "  Live page does not match gh-pages yet; retrying in ${retry_delay}s..."
    sleep "${retry_delay}"
  fi
  attempt=$((attempt + 1))
done

echo >&2
echo "Live HTML differs from the published gh-pages HTML after ${retry_attempts} attempts." >&2
echo "Check the latest GitHub Pages build first, then retry once the CDN cache refreshes." >&2
exit 1
