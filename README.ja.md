# Protection Indicator

[English](README.md) | 日本語

macOS の「システムと App の保護の上書き」を使うアプリがあるときに出る表示
(画面上部のピル型の表示と、メニューバーのアイコン) を隠したり戻したりするツールです。
macOS 27.3 以降が対象です。動作を試したのは 27.3.1 (Apple Silicon) の1台だけです。

## 使う前に知っておいてください

- この表示は「アプリが強い権限を使っている」ことを知らせるものです。隠すと気づけなくなります。
- このアプリには **フルディスクアクセス** (Mac 内のほぼすべてのファイルを読める権限) が必要です。
- Apple の公証を受けていないため、初回は macOS が開くのを止めます。
- 非公式のツールで、無保証です。macOS の更新で動かなくなることがあります。

## 使い方 (アプリ)

1. [Releases](https://github.com/tigercat1124/hide-protection-indicator/releases) から `ProtectionIndicator.zip` をダウンロードして開く
2. `ProtectionIndicator.app` を「アプリケーション」フォルダに移して開く → 止められるので「完了」を押す
3. `システム設定 → プライバシーとセキュリティ` の下の方にある「このまま開く」を押す
4. `システム設定 → プライバシーとセキュリティ → フルディスクアクセス` で `+` を押し、このアプリを追加して ON
5. アプリをもう一度開き、「隠す」か「表示に戻す」を押す

再起動やスリープのあとに表示が戻ったら、もう一度「隠す」を押してください。

### やめるとき

「表示に戻す」を実行 → アプリを削除 → フルディスクアクセスの一覧から `−` で削除。

## 安全かどうか確かめるには

- 実際に処理しているのは [`protection-indicator`](protection-indicator) という約120行のスクリプト1つです。
  読めない場合は、詳しい人か AI に中身を見てもらってください。
- スクリプトにインターネット通信はありません。書き換えるのは下の「仕組み」の設定だけです
  (ほかに、作業用の一時ファイルを作って終了時に消します)。
- ダウンロードしたファイルが配布元と同じかは、`shasum -a 256 ProtectionIndicator.zip` の結果を
  Releases に書かれた値と比べると確認できます。

## スクリプトをターミナルで使う

Releases から `protection-indicator-script.zip` をダウンロードして展開し、そのフォルダで実行します。

```bash
bash protection-indicator hide     # 隠す
bash protection-indicator show     # 表示に戻す
bash protection-indicator status   # 現在の状態を見る
```

この場合は、アプリではなくターミナルにフルディスクアクセスが必要です。
その権限はターミナルで動く全プログラムに及ぶので、使い終わったら OFF にしてください。

アプリは `./build.sh` で自分で作ることもできます。

## 仕組み

- `com.apple.universalaccess` の `APIUsageLiveActivityHiddenClients` に、使用中のアプリを追加する
- `AXVisualSupportAgent` のアイコン表示設定と、Control Center の `trackedApplications` の
  `isAllowed` を false にする
- `AXVisualSupportAgent` と `MenuBarAgent` を再起動する

`show` は非表示リストを空にします (このツール以外で隠したものも表示に戻ります)。

## 参考・ライセンス

[Disbar](https://github.com/stuible/disbar) (MIT) の仕組みを参考にしています。このツールは [MIT License](LICENSE) です。
