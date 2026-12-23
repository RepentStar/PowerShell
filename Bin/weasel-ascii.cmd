@echo off
setlocal
set "server="
for /d %%D in ("C:\Program Files\Rime\weasel-*") do set "server=%%D\WeaselServer.exe"
if defined server "%server%" /ascii
