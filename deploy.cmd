@echo off
REM ============================================================
REM  deploy.cmd - one-click deploy
REM    1. Firestore security rules
REM    2. Website (public/) to Firebase Hosting
REM    3. Commit and push to GitHub (code backup)
REM
REM  Usage:
REM    deploy.cmd                 commit message = current date/time
REM    deploy.cmd fix music       custom commit message
REM
REM  Requires Firebase CLI, logged in:
REM    npm install -g firebase-tools
REM    firebase login
REM
REM  Site: https://math-game-b5295.web.app/
REM
REM  NOTE: keep this file ASCII-only. cmd.exe reads .cmd files in the
REM  console code page (cp950), so UTF-8 Chinese text here can make it
REM  misread lines and run the wrong commands.
REM ============================================================

setlocal
cd /d "%~dp0"

REM Commit message: all arguments, or date/time if none. Quotes are
REM removed so a quoted message cannot break the commands below.
set "MSG=%*"
if not defined MSG set "MSG=Update game (%date% %time%)"
set "MSG=%MSG:"=%"

REM Rules first, then the site: a new page that changes score fields
REM must not hit the old rules.
echo.
echo === 1/4 Deploy Firestore rules ===
call firebase deploy --only firestore:rules
if errorlevel 1 (
  echo.
  echo [ERROR] Rules deploy failed. Check the network and run "firebase login".
  pause
  exit /b 1
)

echo.
echo === 2/4 Deploy website to Firebase Hosting ===
call firebase deploy --only hosting
if errorlevel 1 (
  echo.
  echo [ERROR] Website deploy failed. Check the network and run "firebase login".
  pause
  exit /b 1
)

echo.
echo === 3/4 Commit ===
git add -A
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "%MSG%"
) else (
  echo    No changes, skipping commit.
)

echo.
echo === 4/4 Push to GitHub ===
git push
if errorlevel 1 (
  echo.
  echo [ERROR] Push to GitHub failed. The website is already updated;
  echo         only the code backup is missing. Check the network and
  echo         GitHub login, then run this again.
  pause
  exit /b 1
)

echo.
echo ============================================================
echo  Done! Reload the page to see the update:
echo    https://math-game-b5295.web.app/
echo ============================================================
pause
