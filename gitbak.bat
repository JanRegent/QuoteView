@echo off
setlocal

:: Ziskani aktualniho casu pres PowerShell nezavisle na lokalnim nastaveni Windows
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyMM-dd-HH-mm'"') do set TIMESTAMP=%%i

echo ==========================================
echo  Záloha Quoteview: %TIMESTAMP%
echo ==========================================

:: Pridani vsech zmen
git add .

:: Vytvoreni commitu s nazvem YYMM-DD-HH-MM
git commit -m "%TIMESTAMP%"

:: Odeslani do vzdaleneho repozitare (upravit na origin/main podle tveho nastaveni)
git push -u origin master

echo.
pause
