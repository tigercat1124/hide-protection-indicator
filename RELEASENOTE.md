# Release Notes

## v2.3.0 - 2026-12-27

### 変更点
- `hide` の順番を修正 (許可 → MenuBarAgent 再起動 → 不許可)
- 配布物をアプリとスクリプトの2つに変更

### やったこと・背景
- 表示が完全には消えないという報告への対応。メニューバーアイコンが消えることを確認

## v2.2.0 - 2026-12-27

### 変更点
- アプリの表示を日本語/英語に対応 (Mac の言語で切り替え)
- README を英語にし、日本語版を `README.ja.md` に分離
- スクリプトのメッセージとコメントを英語化

### やったこと・背景
- 海外の利用者にも配布するため

## v2.1.0 - 2026-12-27

### 変更点
- ボタンで操作するアプリ (`app.applescript` / `build.sh`) を追加
- 非エンジニア向けの README と LICENSE を追加

### やったこと・背景
- 配布のため。アプリは未公証 (ad-hoc 署名)

## v2.0.0 - 2026-12-27

### 変更点
- C の実装をやめ、bash スクリプト `protection-indicator` 1本に置き換え (ビルド不要)
- `show` はバックアップからの復元ではなく、非表示リストを削除する

### やったこと・背景
- 構成をシンプルにするため。非公開 API を使わず `defaults` / `plutil` だけで設定を書き換える
- ターミナルにフルディスクアクセスを付けた状態で、`show` → `hide` の設定の書き換えを確認 (画面の表示は未確認)

## v1.0.0 - 2026-12-27

### 変更点
- `protection-indicator.c` を新規作成（hide / show / status の3コマンド）
- Disbar の中核ロジックを C で実装: Live Activity hidden 化 + AXVisualSupportAgent メニューバーアイコン非表示
- `FINDINGS.md` に Disbar 解析結果・権限ブロッカー・次のステップを記録

### やったこと・背景
- macOS 27 の「システムと App の保護の上書き」インジケータを Disbar なしで消すための最小ツールを作成
- 現時点では権限（TCC/`cfprefsd`）の壁で `hide` の書き込みが未完了。`status` とメニューバーアイコン側の `NSStatusItem` 書き込みは動作確認済み

### 対象ファイル
- `protection-indicator.c`
- `README.md`
- `FINDINGS.md`
