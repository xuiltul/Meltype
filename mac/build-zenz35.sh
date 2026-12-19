#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Meltype Contributors
# 新しいアプリの空の Resources/zenzai にだけ展開する。
set -euo pipefail
out="${1:?output directory required}"
cache="${2:?cache directory required}"
mkdir -p "$out" "$cache"
rev=1d50055985c521dde0d784f042b8fbc5fcd6958e
model=3f1dd14ab8e172e9be09ed02b9772678b9b5705a
fetch() {
    if [[ ! -f "$2" || "$(shasum -a 256 "$2" | cut -d' ' -f1)" != "$3" ]]; then
        curl --proto '=https' -fsSL --retry 2 -o "$2" "$1"
    fi
    [[ "$(shasum -a 256 "$2" | cut -d' ' -f1)" == "$3" ]] || { echo "SHA-256 mismatch: $2" >&2; exit 1; }
}
fetch "https://codeload.github.com/azooKey/llama.cpp/tar.gz/$rev" "$cache/$rev.tar.gz" 140fb8c329e4f7f36bed3de7107fde362418f546b4c72dce19cb3dc27b3d35af
fetch "https://huggingface.co/Miwa-Keita/zenz-v3.5-xsmall-gguf/resolve/$model/ggml-model-Q8_0.gguf" "$cache/$model.gguf" 47267b1158ef284d6b1229afd96c66ac6e1c520c41f73219792c49c9381df64b
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tar -xzf "$cache/$rev.tar.gz" --strip-components=1 -C "$tmp"
# この版は HTTP スレッドを join せず、SIGTERM 後に std::terminate する。
# サーバーを停止した後、スレッドが戻ってから main を抜ける。
sed -i '' 's|// t.join(); // FIXME:.*|t.join();|' "$tmp/examples/server/server.cpp"
# 短い読みは CPU で処理する。サーバー自身のモデルダウンロード機能は不要。
cmake -S "$tmp" -B "$tmp/out" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \
    -DGGML_METAL=OFF -DGGML_OPENMP=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_SERVER=ON
cmake --build "$tmp/out" --target llama-server --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-8}"
cp "$tmp/out/bin/llama-server" "$out/llama-server"
cp "$tmp/LICENSE" "$out/LICENSE-llama.cpp.txt"
cp "$cache/$model.gguf" "$out/zenz-v3.5-xsmall-Q8_0.gguf"
cat >"$out/LICENSE-zenz.txt" <<'NOTICE'
zenz-v3.5-xsmall-gguf (Q8_0), Miwa-Keita, unmodified
https://huggingface.co/Miwa-Keita/zenz-v3.5-xsmall-gguf
Creative Commons Attribution-ShareAlike 4.0 International
https://creativecommons.org/licenses/by-sa/4.0/
NOTICE
