-- A button front end for the bundled protection-indicator script.
-- Japanese UI on Japanese systems, English otherwise.
set tool to quoted form of POSIX path of (path to resource "protection-indicator")
set ja to (do shell script "defaults read -g AppleLanguages | sed -n 2p") contains "ja"
if ja then
	set prompt to "「システムと App の保護の上書き」の表示を切り替えます。" & return & return & "実行すると、メニューバーが一瞬ちらつきます。"
	set {cancelName, showName, hideName} to {"キャンセル", "表示に戻す", "隠す"}
	set {hiddenText, shownText} to {"隠しました。", "表示に戻しました。"}
	set failText to "実行できませんでした。"
	set helpText to "初めて使うときは、フルディスクアクセスでこのアプリを ON にしてから、もう一度開いてください。"
	set {closeName, settingsName} to {"閉じる", "設定を開く"}
else
	set prompt to "Show or hide the System & App Protection Override indicators." & return & return & "The menu bar will flicker briefly."
	set {cancelName, showName, hideName} to {"Cancel", "Show", "Hide"}
	set {hiddenText, shownText} to {"The indicators are now hidden.", "The indicators are restored."}
	set failText to "Something went wrong."
	set helpText to "On first use, turn this app ON under Full Disk Access, then open it again."
	set {closeName, settingsName} to {"Close", "Open Settings"}
end if
set choice to button returned of (display dialog prompt buttons {cancelName, showName, hideName} default button hideName cancel button cancelName with title "Protection Indicator")
if choice is hideName then
	set {command, doneText} to {"hide", hiddenText}
else
	set {command, doneText} to {"show", shownText}
end if
try
	do shell script "/bin/bash " & tool & " " & command
	display dialog doneText buttons {"OK"} default button "OK" with title "Protection Indicator"
on error reason
	set answer to button returned of (display dialog failText & return & return & reason & return & return & helpText buttons {closeName, settingsName} default button settingsName with title "Protection Indicator")
	if answer is settingsName then open location "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
end try
