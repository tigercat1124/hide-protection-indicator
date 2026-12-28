# Protection Indicator

English | [日本語](README.ja.md)

Hide or restore the indicators macOS shows while an app uses **System & App Protection Override**:
the pill at the top of the screen and the menu bar icon.
For macOS 27.3 or later. Tried on a single Mac only (27.3.1, Apple Silicon).

## Read this first

- The indicator tells you that an app is using a powerful permission. If you hide it, you lose that notice.
- The app needs **Full Disk Access** (permission to read almost every file on your Mac).
- It is not notarized by Apple, so macOS blocks it the first time.
- Unofficial, no warranty. A macOS update may break it.

## Using the app

1. Download `ProtectionIndicator.zip` from [Releases](https://github.com/tigercat1124/hide-protection-indicator/releases) and unzip it
2. Move `ProtectionIndicator.app` to Applications and open it. When macOS blocks it, click **Done**
3. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**
4. In **System Settings → Privacy & Security → Full Disk Access**, click `+`, add the app and turn it on
5. Open the app again and click **Hide** or **Show**

If the indicator comes back after a restart or sleep, click **Hide** again.

### Removing it

Click **Show**, delete the app, then remove it from the Full Disk Access list with `−`.

## Checking that it is safe

- All the work is done by one short script, [`protection-indicator`](protection-indicator), about 120 lines.
  If you cannot read it, ask someone who can, or an AI assistant.
- The script makes no network connections. It only changes the settings listed under "How it works"
  (and creates temporary files that it deletes on exit).
- To check your download, compare the output of `shasum -a 256 ProtectionIndicator.zip`
  with the value on the release page.

## Script (Terminal)

Download `protection-indicator-script.zip` from Releases, unzip it, and in that folder run:

```bash
bash protection-indicator hide
bash protection-indicator show
bash protection-indicator status
```

Here the terminal, not the app, needs Full Disk Access. That permission applies to every program
run in the terminal, so turn it off when you are done. `./build.sh` builds the app yourself.

## How it works

- Adds the apps in use to `APIUsageLiveActivityHiddenClients` in `com.apple.universalaccess`
- Turns off the `AXVisualSupportAgent` menu bar item and sets `isAllowed` to false
  in Control Center's `trackedApplications`
- Restarts `AXVisualSupportAgent` and `MenuBarAgent`

`show` empties the hidden list, including anything you hid by other means.

## Credits and license

Based on the approach of [Disbar](https://github.com/stuible/disbar) (MIT). Released under the [MIT License](LICENSE).
