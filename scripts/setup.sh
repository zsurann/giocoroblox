#!/usr/bin/env bash
# Installa la toolchain Roblox in .tools/ (Linux x86_64). Sul PC: rokit install.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .tools/bin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

fetch() { # sha256 url destinazione
	curl -fsSL --retry 3 -o "$3" "https://$2"
	echo "$1  $3" | sha256sum -c --quiet
}
tool() { # nome sha256 url
	fetch "$2" "github.com/$3" "$tmp/$1.zip"
	unzip -qo "$tmp/$1.zip" "$1" -d .tools/bin
	chmod +x ".tools/bin/$1"
}

tool rojo 4d451aa970f3c5f2bd28382fab7998c4e4e15c2090ba5dbd59b807d6eeacd863 rojo-rbx/rojo/releases/download/v7.8.1/rojo-7.8.1-linux-x86_64.zip
tool lune 319d7ffaca3a0c18ce3bea918f05a9c4d92baec66b9dde4b497d528bdead6b7e lune-org/lune/releases/download/v0.11.2/lune-0.11.2-linux-x86_64.zip
tool stylua 0614b17b21f02f8ac6f39723c5a2f1920c3421ecefa4e5a79e0e7a871d821849 JohnnyMorganz/StyLua/releases/download/v2.7.0/stylua-linux-x86_64.zip
tool wally 21fdbb53dfee397fd21ca7fdd208db65cff0f87f0fd045cdb594b951981bd73f UpliftGames/wally/releases/download/v0.3.2/wally-v0.3.2-linux.zip
tool luau-lsp 8da6ed202c577bca5907ba40d43eb8f50c8807f427a866622c8831fdc11418c2 JohnnyMorganz/luau-lsp/releases/download/1.71.0/luau-lsp-linux-x86_64.zip
tool selene 713a9c35758e51ca008a00f6fdc2bdfe36504a04212f06e63013fa5a6fe41168 Kampfkarren/selene/releases/download/0.33.0/selene-0.33.0-linux.zip
fetch e722cb7e0c4f50402f29c1d60d45fa9be107a5166627b0d3fa503c307df4069f raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.71.0/scripts/globalTypes.d.luau .tools/globalTypes.d.luau

# rbx-headless non ha binari pubblicati: si compila (circa 3 minuti).
# SKIP_HEADLESS=1 salta la compilazione: serve solo per le simulazioni.
versione=$(sha256sum scripts/rbx-headless.patch | cut -c1-16) # una copia compilata con un'altra correzione si rifà
if [ -z "${SKIP_HEADLESS:-}" ] && { [ ! -x .tools/bin/rbx-headless ] || [ "$(cat .tools/rbx-headless.versione 2>/dev/null)" != "$versione" ]; }; then
	sorgente=$(mktemp -d)
	git init -q "$sorgente"
	git -C "$sorgente" fetch -q --depth 1 https://github.com/Intelfy-Co/rbx-headless c59a44d53feb0f45f3323b8ce6336f8283183f9e
	git -C "$sorgente" checkout -q FETCH_HEAD
	# Un terzo di calcolo in meno, stessi risultati: le 508 prove del simulatore passano.
	git -C "$sorgente" apply "$PWD/scripts/rbx-headless.patch"
	cargo install --locked --quiet --force --root .tools --path "$sorgente"
	rm -rf "$sorgente"
	echo "$versione" >.tools/rbx-headless.versione
fi
echo "Toolchain pronta in .tools/bin"
