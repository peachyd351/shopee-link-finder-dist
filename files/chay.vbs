' Chay Shopee Link Finder an, khong cua so den. Dong cua so web la tool tu tat.
Set sh = CreateObject("WScript.Shell")
goc = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\"))
sh.CurrentDirectory = goc
sh.Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & goc & "chay.ps1""", 0, False
