#!/bin/bash
# build.sh — builds TidyBar.app and wraps it in a distributable TidyBar.dmg
# Usage: bash build.sh
# Requirements: xcodegen (brew install xcodegen), Xcode Command Line Tools

set -e

APP_NAME="TidyBar"
BUILD_DIR=".build"
RELEASE_DIR="${BUILD_DIR}/Build/Products/Release"
APP_BUNDLE="${APP_NAME}.app"
DMG_NAME="${APP_NAME}.dmg"
STAGING_DIR=".dmg_staging"

echo "🍫  Building ${APP_NAME}…"

# ── 1. Generate .xcodeproj ───────────────────────────────────────────────────
xcodegen generate

# ── 2. Compile ───────────────────────────────────────────────────────────────
xcodebuild \
  -project "${APP_NAME}.xcodeproj" \
  -scheme "${APP_NAME}" \
  -configuration Release \
  -derivedDataPath "${BUILD_DIR}" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="-" \
  -quiet

echo "✅  ${APP_BUNDLE} built."

# ── 3. Copy to project root for packaging ────────────────────────────────────
rm -rf "${APP_BUNDLE}"
cp -Rf "${RELEASE_DIR}/${APP_BUNDLE}" "${APP_BUNDLE}"

# ── 4. Sign ──────────────────────────────────────────────────────────────────
# Sign with a stable local cert to keep Accessibility permission across rebuilds.
# One-time setup: Keychain Access → Certificate Assistant → Create a Certificate
#   Name: "TidyBar Dev"  Type: Code Signing  Identity: Self Signed Root
SIGN_IDENTITY="TidyBar Dev"
if security find-certificate -c "${SIGN_IDENTITY}" &>/dev/null; then
  codesign --force --deep --sign "${SIGN_IDENTITY}" "${APP_BUNDLE}" 2>&1 \
    && echo "✍️   Signed with '${SIGN_IDENTITY}'" \
    || echo "⚠️   Signing failed — Accessibility permission may reset on reinstall"
else
  echo "⚠️   '${SIGN_IDENTITY}' cert not found — Accessibility permission will reset on each reinstall"
  echo "     Fix: Keychain Access → Certificate Assistant → Create a Certificate (Code Signing, name: TidyBar Dev)"
  codesign --force --deep --sign - "${APP_BUNDLE}" 2>/dev/null || true
fi
xattr -cr "${APP_BUNDLE}" 2>/dev/null || true

# ── 5. Build DMG ─────────────────────────────────────────────────────────────
echo "💿  Creating ${DMG_NAME}…"

rm -rf "${STAGING_DIR}" "${DMG_NAME}"
mkdir "${STAGING_DIR}"
cp -R "${APP_BUNDLE}" "${STAGING_DIR}/"
ln -s /Applications "${STAGING_DIR}/Applications"

if hdiutil create \
  -volname "${APP_NAME}" \
  -srcfolder "${STAGING_DIR}" \
  -ov \
  -format UDZO \
  "${DMG_NAME}" 2>/dev/null; then
  echo "💿  ${DMG_NAME} created."
else
  echo "⚠️   DMG creation failed — skipping (${APP_BUNDLE} is still usable)"
fi

rm -rf "${STAGING_DIR}"

echo ""
echo "🎉  Done!"
echo ""
echo "   ${APP_BUNDLE}  — drag to /Applications to install locally"
echo "   ${DMG_NAME}    — share this file"
echo ""
echo "   First launch: right-click → Open to bypass Gatekeeper"
