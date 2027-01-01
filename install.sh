#!/bin/sh
# Installs DsCode on Linux for the current user. No root is needed.
#   curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
# Running it again updates the installation. To undo: dscode --uninstall
set -eu

main() {
  api="${DSCODE_RELEASE_API:-https://api.github.com/repos/andrelncampos/dscode-public/releases/latest}"
  target="${DSCODE_INSTALL_DIR:-$HOME/.local/share/dscode}"

  [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || fail "There is a package only for Linux x64."
  for tool in curl tar sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || fail "$tool is required."
  done

  temp="$(mktemp -d)"
  trap 'rm -rf "$temp"' EXIT

  urls="$(curl -fsSL "$api" | tr ',' '\n' | sed -n 's/.*"browser_download_url": *"\([^"]*\)".*/\1/p')"
  package_url="$(printf '%s\n' "$urls" | grep -- '-linux-x64\.tar\.gz$' | head -n 1 || true)"
  checksums_url="$(printf '%s\n' "$urls" | grep '/checksums\.txt$' | head -n 1 || true)"
  [ -n "$package_url" ] && [ -n "$checksums_url" ] || fail "The latest release has no Linux package."
  name="${package_url##*/}"

  echo "Downloading $name..."
  curl -fsSL -o "$temp/$name" "$package_url"
  curl -fsSL -o "$temp/checksums.txt" "$checksums_url"
  digest="$(sha256sum "$temp/$name" | cut -d ' ' -f 1)"
  tr -d '\r' <"$temp/checksums.txt" | grep -qxF "$digest  $name" ||
    fail "The download does not match the published checksum. Nothing was installed."

  mkdir "$temp/files"
  tar -xzf "$temp/$name" -C "$temp/files"
  [ -f "$temp/files/dscode" ] || fail "The package has no dscode program."
  mkdir -p "$target"
  # Removing first lets a running DsCode keep its own copy until it closes.
  rm -f "$target/dscode" "$target/node"
  cp -R "$temp/files/." "$target/"
  chmod +x "$target/dscode"
  echo "$("$target/dscode" --version | head -n 1) is in $target"
  "$target/dscode" --install
}

fail() {
  echo "dscode: $1" >&2
  exit 1
}

main "$@"
