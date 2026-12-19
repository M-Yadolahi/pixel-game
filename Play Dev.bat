@echo off
cd /d "%~dp0"
".engine\Godot_v4.5.1-stable_win64.exe" --path . --debug
if errorlevel 1 pause
