@echo off
:: ~ prepkit ~
::     /\_/\
::    ( o.o )
::   _(__u__)_    @Zielonyziomek
::  |         |   Roblox Prepkit
::  |_________|   github.com/zielonyxiom/roblox-prepkit
:: ~ ~ ~
rem Roblox Prepkit:  gamekit.cmd new "My Game" ..\MyGame     gamekit.cmd add ..\ExistingGame     gamekit.cmd doctor
setlocal
set "HERE=%~dp0"
where python >nul 2>nul
if errorlevel 1 goto trypy
python "%HERE%tools\gamekit\run.py" %*
exit /b %errorlevel%
:trypy
where py >nul 2>nul
if errorlevel 1 goto nopython
py -3 "%HERE%tools\gamekit\run.py" %*
exit /b %errorlevel%
:nopython
echo Python 3.10 or newer was not found. Install it:  winget install Python.Python.3.12
exit /b 1
