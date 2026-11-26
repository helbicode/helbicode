#!/bin/sh
# Installer Helbi Code untuk Linux, macOS, dan Termux/Android.
# Unduh binary yang sesuai dengan OS/arch dari GitHub Releases terbaru,
# verifikasi SHA256, pasang ke ~/.local/bin, lalu daftarkan provider "helbi".

set -eu

REPO="helbicode/helbicode"
RELEASE_URL="https://github.com/$REPO/releases/latest/download"
PROVIDER_NAME="helbi"
BASE_API="https://api.helbi.id/v1"

info() { printf '%s\n' "$*"; }
fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

tmp=""
cleanup() {
	stty echo 2>/dev/null || true
	if [ -n "$tmp" ]; then rm -rf "$tmp" 2>/dev/null || true; fi
}
trap cleanup 0
trap 'cleanup; exit 1' 1 2 3 15

fetch() {
	if command -v curl >/dev/null 2>&1; then
		curl -fL --retry 3 --connect-timeout 15 -o "$2" "$1"
	elif command -v wget >/dev/null 2>&1; then
		wget -q -O "$2" "$1"
	else
		fail "dibutuhkan curl atau wget untuk mengunduh binary"
	fi
}

checksum_of() {
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum "$1" | awk '{print $1}'
	elif command -v shasum >/dev/null 2>&1; then
		shasum -a 256 "$1" | awk '{print $1}'
	else
		fail "dibutuhkan sha256sum atau shasum untuk verifikasi checksum"
	fi
}

# --- 1. Cek lingkungan -------------------------------------------------------
os_raw=$(uname -s)
case "$os_raw" in
Linux) os=linux ;;
Darwin) os=darwin ;;
MINGW* | MSYS* | CYGWIN*) fail "install.sh tidak mendukung Windows. Unduh helbicode-windows-amd64.exe dari $RELEASE_URL lalu lihat README." ;;
*) fail "OS tidak didukung: $os_raw" ;;
esac

if [ -n "${TERMUX_VERSION:-}" ] || [ "$(uname -o 2>/dev/null || true)" = "Android" ]; then
	os=android
fi

arch_raw=$(uname -m)
case "$arch_raw" in
x86_64 | amd64) arch=amd64 ;;
aarch64 | arm64) arch=arm64 ;;
*) fail "arsitektur CPU tidak didukung: $arch_raw" ;;
esac

asset="helbicode-$os-$arch"
info "Lingkungan: $os_raw / $arch_raw -> $asset"

[ -n "${HOME:-}" ] || fail "variabel HOME tidak diset"
tmp=$(mktemp -d 2>/dev/null || mktemp -d -t helbicode)

# --- 2. Unduh + verifikasi ---------------------------------------------------
binary="$tmp/$asset"
sums="$tmp/SHA256SUMS"

info "Mengunduh $asset dari rilis terbaru..."
fetch "$RELEASE_URL/$asset" "$binary" || fail "gagal mengunduh $asset. Cek https://github.com/$REPO/releases"
fetch "$RELEASE_URL/SHA256SUMS" "$sums" || fail "gagal mengunduh SHA256SUMS"

expected=$(grep -F "  $asset" "$sums" | awk '{print $1}' | head -n 1)
[ -n "$expected" ] || fail "checksum untuk $asset tidak ada di SHA256SUMS"
actual=$(checksum_of "$binary")
[ "$actual" = "$expected" ] || fail "checksum tidak cocok. Unduhan dibatalkan."

# --- 3. Pasang + PATH --------------------------------------------------------
install_dir="$HOME/.local/bin"
mkdir -p "$install_dir"
target="$install_dir/helbicode"
if command -v install >/dev/null 2>&1; then
	install -m 755 "$binary" "$target"
else
	cp "$binary" "$target"
	chmod 755 "$target"
fi

rc=""
case "${SHELL:-}" in
*/zsh) rc="$HOME/.zshrc" ;;
*/bash) rc="$HOME/.bashrc" ;;
*) rc="" ;;
esac
if [ -z "$rc" ] || [ ! -e "$rc" ]; then
	for candidate in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile" "$HOME/.bash_profile"; do
		if [ -e "$candidate" ]; then rc="$candidate"; break; fi
	done
fi
[ -n "$rc" ] || rc="$HOME/.profile"

if ! grep -Fq '# helbicode' "$rc" 2>/dev/null; then
	printf '\n# helbicode\nexport PATH="%s:$PATH"\n' "$install_dir" >>"$rc"
fi
export PATH="$install_dir:$PATH"

# --- 4. Daftarkan provider helbi --------------------------------------------
api_key="${HELBICODE_API_KEY:-}"
if [ -z "$api_key" ]; then
	if [ -t 0 ]; then
		printf 'API key Helbi (helbi.id): '
		if stty -echo 2>/dev/null; then
			IFS= read -r api_key || true
			stty echo 2>/dev/null || true
			printf '\n'
		else
			IFS= read -r api_key || true
		fi
	else
		info "Stdin bukan terminal. Setup provider dilewati; jalankan 'helbicode connect' nanti."
	fi
fi

if [ -n "$api_key" ]; then
	info "Memverifikasi API key ke $BASE_API/models..."
	if command -v curl >/dev/null 2>&1; then
		if curl -fsS --max-time 20 -H "Authorization: Bearer $api_key" "$BASE_API/models" >/dev/null 2>&1; then
			verified=1
		else
			verified=0
		fi
	else
		if wget -q -O /dev/null --header="Authorization: Bearer $api_key" --timeout=20 "$BASE_API/models" 2>/dev/null; then
			verified=1
		else
			verified=0
		fi
	fi
	[ "$verified" -eq 1 ] || fail "API key gagal diverifikasi. Key tidak disimpan; cek lagi lalu jalankan installer ulang."

	global_dir="$HOME/.helbicode"
	mkdir -p "$global_dir"
	chmod 700 "$global_dir" 2>/dev/null || true
	providers_path="$global_dir/providers.json"
	config_path="$global_dir/config.json"

	if command -v python3 >/dev/null 2>&1; then
		HELBICODE_INSTALL_KEY="$api_key" python3 - "$providers_path" "$config_path" "$PROVIDER_NAME" "$BASE_API" <<'PY'
import json
import os
import sys

providers_path, config_path, name, base_url = sys.argv[1:5]
key = os.environ["HELBICODE_INSTALL_KEY"]


def read_json(path, default):
    try:
        with open(path, encoding="utf-8") as handle:
            return json.load(handle)
    except FileNotFoundError:
        return default


def write_json(path, data):
    with open(path, "w", encoding="utf-8") as handle:
        json.dump(data, handle, indent=2, ensure_ascii=False)
        handle.write("\n")
    os.chmod(path, 0o600)


doc = read_json(providers_path, {"providers": []})
if not isinstance(doc, dict) or not isinstance(doc.get("providers", []), list):
    raise SystemExit("format providers.json tidak dikenali")
providers = doc.get("providers", [])
for provider in providers:
    if isinstance(provider, dict) and provider.get("name") == name:
        provider["base_url"] = base_url
        provider["api_key"] = key
        break
else:
    providers.append({"name": name, "base_url": base_url, "api_key": key})
doc["providers"] = providers
write_json(providers_path, doc)

config = read_json(config_path, {})
if not isinstance(config, dict):
    config = {}
config["current_provider"] = name
config["current_model"] = ""
write_json(config_path, config)
PY
	else
		if [ -e "$providers_path" ] || [ -e "$config_path" ]; then
			info "python3 tidak tersedia dan config sudah ada. Tambahkan provider manual lewat 'helbicode connect'."
		else
			escaped=$(printf '%s' "$api_key" | sed 's/\\/\\\\/g; s/"/\\"/g')
			printf '{\n  "providers": [\n    {\n      "name": "helbi",\n      "base_url": "%s",\n      "api_key": "%s"\n    }\n  ]\n}\n' "$BASE_API" "$escaped" >"$providers_path"
			printf '{\n  "current_provider": "helbi",\n  "current_model": "",\n  "mode": "single"\n}\n' >"$config_path"
			chmod 600 "$providers_path" "$config_path"
		fi
	fi
	unset api_key
	info "Provider 'helbi' tersimpan di $providers_path (izin 600)."
fi

# --- 5. Selesai --------------------------------------------------------------
info ""
info "Helbi Code terpasang: $target"
version=$("$target" --version 2>/dev/null || true)
[ -n "$version" ] && info "$version"
info "Buka terminal baru (atau jalankan: . \"$rc\") lalu ketik: helbicode"
info "Di lobby, buka /models untuk memilih model sebelum mulai chat."
