#!/bin/bash
# install.sh — quit running TidyBar, install to /Applications, relaunch
# Run after build.sh: npm run migrate (or bash install.sh directly)

set -e

APP_NAME="TidyBar"
APP_BUNDLE="${APP_NAME}.app"
DEST="/Applications/${APP_BUNDLE}"

if [ ! -d "${APP_BUNDLE}" ]; then
  echo "❌  ${APP_BUNDLE} not found — run 'npm run build' first"
  exit 1
fi

if pgrep -xq "${APP_NAME}"; then
  echo "⏹   Quitting ${APP_NAME}…"
  osascript -e "quit app \"${APP_NAME}\"" 2>/dev/null || pkill -x "${APP_NAME}" || true
  sleep 1
fi

echo "📦  Installing to ${DEST}…"
rm -rf "${DEST}"
cp -R "${APP_BUNDLE}" "${DEST}"
xattr -cr "${DEST}" 2>/dev/null || true

sleep 0.5
echo "🚀  Launching ${APP_NAME}…"
open "${DEST}"

echo ""
echo "✅  Done."
