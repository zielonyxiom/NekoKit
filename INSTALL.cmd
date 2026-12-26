@echo off
:: ~ nekokit ~
::     /\_/\
::    ( o.o )
::   _(__u__)_    @Zielonyziomek
::  |         |   NekoKit
::  |_________|   github.com/zielonyxiom/NekoKit
:: ~ ~ ~
rem Double click me: installs the tools, step by step. You can stop at any time.
title NekoKit setup
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup\setup-windows.ps1" %*
pause
