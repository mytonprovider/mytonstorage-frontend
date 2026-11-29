#!/bin/sh
set -eu

html=/usr/share/nginx/html

if ! grep -Eq '%(SITE_URL|API_URL|TONCONNECT_MANIFEST_URL)%' "$html/index.html"; then
  echo "$0: no placeholders in index.html, the urls stay as built"
  exit 0
fi

site_url=${SITE_URL:-https://mytonstorage.org}
api_url=${API_URL:-https://mytonstorage.org}
manifest_url=${TONCONNECT_MANIFEST_URL:-$site_url/tonconnect-manifest.json}

check() {
  case $2 in
    *[!A-Za-z0-9.:/_~-]*) ;;
    *) printf '%s\n' "$2" | grep -Eqx 'https?://[A-Za-z0-9.-]+(:[0-9]+)?(/[A-Za-z0-9._~-]+)*' && return ;;
  esac
  echo "$0: $1 must be an http(s) url without a trailing slash, got '$2'" >&2
  exit 1
}

check SITE_URL "$site_url"
check API_URL "$api_url"
check TONCONNECT_MANIFEST_URL "$manifest_url"

for file in index.html tonconnect-manifest.json; do
  sed -e "s|%SITE_URL%|$site_url|g" \
    -e "s|%API_URL%|$api_url|g" \
    -e "s|%TONCONNECT_MANIFEST_URL%|$manifest_url|g" \
    "$html/$file" > "$html/$file.tmp"
  mv "$html/$file.tmp" "$html/$file"
done

echo "$0: SITE_URL=$site_url API_URL=$api_url TONCONNECT_MANIFEST_URL=$manifest_url"
