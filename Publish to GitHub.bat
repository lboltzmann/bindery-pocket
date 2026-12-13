@echo off
rem Publishes The Bindery files to GitHub (lboltzmann/bindery-pocket).
rem Double-click after exporting your library or after changes to the app.
rem Only these files are ever added: bindery-library.json, bindery-lite.html and bookshelf.html.
rem Nothing else in the folder is touched. Code changes may already be committed with their
rem own messages; this script pushes those too.
setlocal
cd /d "%~dp0"

where git >nul 2>&1
if errorlevel 1 (
  echo Git was not found. Install Git for Windows, then try again.
  goto :end
)

git add -- bindery-library.json bindery-lite.html bookshelf.html "Publish to GitHub.bat"
if errorlevel 1 (
  echo Could not stage the files. See the message above.
  goto :end
)

git diff --cached --quiet
if not errorlevel 1 (
  set AHEAD=0
  for /f %%n in ('git rev-list --count origin/main..main 2^>nul') do set AHEAD=%%n
  call :checkahead
  goto :end
)

echo Files to publish:
git diff --cached --name-status
echo.

for /f %%d in ('powershell -NoProfile -Command "Get-Date -Format MM_dd_yyyy"') do set STAMP=%%d
git commit -q -m "Update to library %STAMP%"
if errorlevel 1 (
  echo The commit failed. See the message above.
  goto :end
)

git push origin main
if errorlevel 1 (
  echo.
  echo The commit was saved on this computer, but the push to GitHub failed.
  echo Check your internet connection or GitHub sign-in, then run this again -- it will push the saved commit.
  goto :end
)

echo.
echo Published to GitHub.

:end
echo.
pause
exit /b 0

:checkahead
if "%AHEAD%"=="0" (
  echo Nothing has changed since the last publish. Nothing to do.
  exit /b 0
)
echo No new changes, but %AHEAD% earlier commit^(s^) never reached GitHub. Pushing them now...
git push origin main
if errorlevel 1 (
  echo The push failed again. Check your internet connection or GitHub sign-in.
) else (
  echo Published to GitHub.
)
exit /b 0
