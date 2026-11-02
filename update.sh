#!/bin/sh
set -e

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

url=$(curl -s https://api.github.com/repos/alpinejs/alpine/releases/latest \
	  | jq -r '.tarball_url')

curl -L "$url" | tar -xzf - -C "$tmpdir"

srcdir=$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d)

(
	cd "$srcdir"
	npm install --no-audit --no-fund
	npm run build
)

cp "$srcdir/packages/alpinejs/dist/cdn.js" ./alpine.js

# npm install uglify-js -g

uglifyjs alpine.js --source-map -o alpine.min.js
