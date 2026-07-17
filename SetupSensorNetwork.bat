@echo off
:: Self-elevating launcher for SetupSensorNetwork.ps1
cd /d "%~dp0"
powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0SetupSensorNetwork.ps1\"'"
