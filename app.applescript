-- 同梱の protection-indicator スクリプトをボタンで実行するだけのアプリ
set tool to quoted form of POSIX path of (path to resource "protection-indicator")
set choice to button returned of (display dialog "「システムと App の保護の上書き」の表示を切り替えます。" & return & return & "実行すると、メニューバーが一瞬ちらつきます。" buttons {"キャンセル", "表示に戻す", "隠す"} default button "隠す" cancel button "キャンセル" with title "Protection Indicator")
if choice is "隠す" then
	set command to "hide"
else
	set command to "show"
end if
try
	set message to do shell script "/bin/bash " & tool & " " & command
	display dialog message buttons {"OK"} default button "OK" with title "Protection Indicator"
on error reason
	set answer to button returned of (display dialog "実行できませんでした。" & return & return & reason & return & return & "初めて使うときは、フルディスクアクセスでこのアプリを ON にしてから、もう一度開いてください。" buttons {"閉じる", "設定を開く"} default button "設定を開く" with title "Protection Indicator")
	if answer is "設定を開く" then open location "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
end try
