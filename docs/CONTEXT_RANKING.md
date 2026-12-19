# 前後の文から同音異義語を選ぶ

このブランチは Meltype v1.8.0 を基にしています。変換モデルの変更や外部サービスへの送信はありません。

## 使い方

標準の文脈辞書にも適用されます。独自の手がかりを加える場合は、データフォルダー内の `dictionaries/contexts.txt` に UTF-8 で記入し、Meltype を再起動してください。Mac での標準の場所は `~/Library/Application Support/Meltype/dictionaries/contexts.txt` です。

```text
はし 橋 : 渡る 河川
はし 箸 : 食卓 つまむ
```

候補ごとに一致する手がかりの数を比較し、同数なら変換中の文節に一番近い手がかりを優先します。距離も同じなら辞書の順を保ちます。前後を別々に照合するため、文節の両側に分かれた文字は一語として扱いません。

Mac では入力欄が長い範囲の取得に応じない場合、直前 20 文字、直後 2 文字の短い範囲で各 1 回まで再試行します。入力欄が周囲の文字を返さない場合は、その部分を使えません。パスワード欄として認識した場合は従来どおり取得しません。

## ビルドと検証

[Mac 版のビルド手順](../mac/README.md)に従ってください。個人の辞書・設定・履歴は不要です。

```sh
dotnet test --project src/Meltype.Core.Tests
python3 src/Meltype.Core.CApi/tests/test-native-boundaries.py mac/build/Meltype.app/Contents/Frameworks/libMeltypeNative.dylib
python3 mac/Tests/test-mac-boundaries.py mac/build/Meltype.app/Contents/Frameworks/libMeltypeNative.dylib
```
