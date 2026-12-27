# 調査メモ: Protection Override インジケータ非表示

作業日: 2026-12-27 / 環境: macOS 27.3.1 (Apple Silicon)

## 目的

macOS 27 で追加された「システムと App の保護の上書き（System & App Protection Override、旧 Accessibility 権限）」使用中に出る表示を消す。
Disbar (https://github.com/stuible/disbar) の中核機能だけを CLI ツールとして切り出す。

## 対象となる2つの表示

1. **Live Activity** — Dynamic Island 搭載 Mac の画面右上に出るピル型インジケータ
2. **フォールバックメニューバーアイコン** — Live Activity を出せない/隠した時に `AXVisualSupportAgent` が出す常駐アイコン。通常の macOS 設定では消せない

## Disbar の仕組み（ソース解析結果）

### Live Activity を隠す

- `libAccessibility.dylib` の private API:
  - `_AXAPIUsageSetLiveActivityHiddenForClient(CFStringRef clientID, Boolean hidden)`
  - `_AXAPIUsageLiveActivityHiddenForClient(CFStringRef clientID) -> Boolean`
- 保存先: `~/Library/Preferences/com.apple.universalaccess.plist` の `APIUsageLiveActivityHiddenClients`（文字列配列）
- clientID は `DisplayInUseState`（同 plist 内のバイナリ plist）の `clients[].client.identityKey` から取得。`bundle:` / `path:` プレフィックスを除いたものが ID
- 注意: private API は cfprefsd が書き込みを拒否しても `true` を返すことがある。Disbar は `defaults export` を別プロセスで読んで永続化を検証し、失敗時は `defaults write` にフォールバックする

### メニューバーアイコンを隠す

2箇所を変更:

1. `com.apple.accessibility.AXVisualSupportAgent` の `NSStatusItem VisibleCC Item-0` を `false`（current host + any host の両方）
2. Control Center の `trackedApplications` 許可リストで `com.apple.accessibility.AXVisualSupportAgent` の `isAllowed` を `false`
   - 場所: `~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter.plist` の `trackedApplications`（バイナリ plist の配列。キー/値が交互に並ぶ）
   - エントリが無ければ先頭に挿入: key=`{"bundle":{"_0":"<bundle id>"}}`, value=`{"isAllowed":false,"location":key,"menuItemLocations":[key]}`

### 重要な罠: isAllowed フリップ

`MenuBarAgent` は `trackedApplications` の `isAllowed` を **アイコン作成後の allowed→disallowed 変更** でしか尊重しない。新規作成時の `isAllowed=false` は無視される（ログイン・スリープ復帰・MenuBarAgent 再起動でアイコンが復活する）。

Disbar の対策:
- アイコン非表示中は `isAllowed=true` のまま待ち、ログでアイコン作成を検知した瞬間に `false` にフリップ
- 既にアイコンが出ている場合は `true → 待機 → false` のフリップで消す
- フリップが効かない場合は `killall MenuBarAgent` で再起動させる

このツールはワンショットなので、`hide` 実行時に `killall AXVisualSupportAgent MenuBarAgent` して再読み込みさせる簡易版にした。

## 実装: protection-indicator.c

`hide` / `show` / `status` の3コマンド。

- Live Activity: 検出した全クライアント + 既存 hidden を private API で hidden 化。`show` は初回 `hide` 時に `~/.protection-indicator/hidden-clients.txt` へバックアップしたリストを復元
- メニューバーアイコン: `NSStatusItem VisibleCC Item-0=false` + `trackedApplications` の `isAllowed=false` + エージェント再起動
- Control Center 側は Disbar と同じ `_CFPreferences*WithContainer` SPI を `dlsym` で呼ぶ（`group.com.apple.controlcenter` は TCC 保護のため）

ビルド:

```bash
cc -O2 -o protection-indicator protection-indicator.c -framework CoreFoundation
```

## 検証済み（権限なしの状態）

- `status`: `DisplayInUseState` から使用中のアプリを検出
- `NSStatusItem VisibleCC Item-0=false` は `com.apple.accessibility.AXVisualSupportAgent` ドメインに書き込み成功・plist 永続化を確認
- `group.com.apple.controlcenter` は `defaults` / `CFPreferences` / 直接読み取りすべて `Operation not permitted`（TCC）

## ブロッカー（未解決）

`com.apple.universalaccess` と `group.com.apple.controlcenter` への書き込みが権限不足で拒否される。

- `defaults write com.apple.universalaccess ...` → `cfprefsd` が `user-preference-write or file-write-data sandbox access` で拒否（`com.apple.finder` 等の他ドメインは書けるのでドメイン固有の保護）
- private API `_AXAPIUsageSetLiveActivityHiddenForClient` → `true` を返すが `defaults export` で永続化を確認できず（cfprefsd 拒否）
- `group.com.apple.controlcenter` → 読み取りすら TCC 拒否

Disbar は NSOpenPanel でのファイル/フォルダ個別許可、または Full Disk Access で突破している。CLI ツールでは個別許可をユーザに取らせるのが難しいため、**バイナリへの FDA 付与**が現実的な経路。

advisor 相談（2026-12-27）: FDA は試す価値があるが「十分条件」とは断定不可。`cfprefsd` のドメイン単位拒否はファイルアクセス許可と別問題の可能性。private API の `true` は永続化の証明にならない点は実測でも確認済み。

## 次のステップ

1. ユーザが `protection-indicator` バイナリにフルディスクアクセスを付与
2. `./protection-indicator hide` を再実行し、`defaults export com.apple.universalaccess` で `APIUsageLiveActivityHiddenClients` の永続化と `trackedApplications` の `isAllowed=false` を検証
3. 画面上で Live Activity ピルとメニューバーアイコンが消えることを目視確認
4. FDA でも `universalaccess` が書けない場合は、Disbar 同様に NSOpenPanel を出す最小 GUI ヘルパーを検討

## 追記 (2026-12-27): 解決とスクリプト化

上の「実装」「ブロッカー」「次のステップ」は C 版 (v1.0.0) 当時の記録。

- 起動元のターミナルにフルディスクアクセスを付けると書き込みが通った
- v2.0.0 で bash スクリプトに置き換え。private API なしで `defaults write` が通ることを確認

## 参考にした Disbar のファイル

- `Sources/LiveActivity/ProtectionOverrideManager.swift` — private API、`APIUsageLiveActivityHiddenClients`、`DisplayInUseState` パース
- `Sources/MenuBarIcon/ControlCenterAllowlist.swift` — `trackedApplications` の読み書き、`isAllowed` フリップ、`NSStatusItem VisibleCC Item-0`
- `Sources/MenuBarIcon/ContainerPreferences.swift` — `_CFPreferences*WithContainer` SPI
- `Sources/MenuBarIcon/ControlCenterMenuBarHider.swift` — フリップタイミング、`killall MenuBarAgent`
- `Sources/App/FileAccess.swift` — アクセス権の種類（NSOpenPanel 個別許可 / FDA）
