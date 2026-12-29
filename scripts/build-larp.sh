#!/usr/bin/env bash
set -Eeuo pipefail

LARP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LARP_BUILD="${LARP_BUILD:-$LARP_ROOT/build}"
LARP_DERIVED_DATA="${LARP_DERIVED_DATA:-$LARP_BUILD/DerivedData}"
PROJECT="$LARP_ROOT/lara.xcodeproj"
SCHEME="${LARP_SCHEME:-lara}"
EXPECTED_BUNDLE_ID="com.lumid.larp"

command -v xcodebuild >/dev/null 2>&1 || { echo 'ERROR: xcodebuild is required (run this script on macOS with Xcode).' >&2; exit 127; }
[[ -d "$PROJECT" ]] || { echo "ERROR: Xcode project not found: $PROJECT" >&2; exit 1; }
mkdir -p "$LARP_BUILD"

printf 'Building scheme %s for iOS (unsigned)...\n' "$SCHEME"
if ! xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$LARP_DERIVED_DATA" \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  build > "$LARP_BUILD/xcodebuild.log" 2>&1; then
  tail -n 120 "$LARP_BUILD/xcodebuild.log" >&2
  exit 1
fi

PRODUCTS="$LARP_DERIVED_DATA/Build/Products/Release-iphoneos"
[[ -d "$PRODUCTS" ]] || { echo "ERROR: Xcode products folder missing: $PRODUCTS" >&2; exit 1; }

python3 - "$PRODUCTS" "$LARP_BUILD" "$EXPECTED_BUNDLE_ID" <<'PY'
from pathlib import Path
import hashlib, plistlib, shutil, stat, sys, zipfile

products, build, expected_id = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
candidates = []
for app in products.glob('*.app'):
    info_path = app / 'Info.plist'
    if not info_path.is_file():
        continue
    try:
        info = plistlib.loads(info_path.read_bytes())
    except Exception:
        continue
    if info.get('CFBundleIdentifier') == expected_id:
        candidates.append((app, info))
if len(candidates) != 1:
    found = []
    for app in products.glob('*.app'):
        try:
            info = plistlib.loads((app / 'Info.plist').read_bytes())
            found.append(f"{app.name}: {info.get('CFBundleIdentifier')}")
        except Exception:
            found.append(f"{app.name}: unreadable Info.plist")
    raise SystemExit(f"Expected exactly one .app with bundle ID {expected_id}; found {len(candidates)}. Products: {found}")
app, info = candidates[0]
executable = info.get('CFBundleExecutable')
if not executable or not (app / executable).is_file():
    raise SystemExit(f"App executable missing: {executable!r}")
if info.get('CFBundlePackageType') != 'APPL':
    raise SystemExit(f"Unexpected package type: {info.get('CFBundlePackageType')!r}")

package = build / 'Package'
if package.exists():
    shutil.rmtree(package)
payload = package / 'Payload'
payload.mkdir(parents=True)
shutil.copytree(app, payload / 'Larp.app', ignore=shutil.ignore_patterns('._*', '.DS_Store', '__MACOSX'))
ipa = build / 'Larp-unsigned.ipa'
ipa.unlink(missing_ok=True)
with zipfile.ZipFile(ipa, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
    def add_dir(name):
        entry = zipfile.ZipInfo(name)
        entry.create_system = 3
        entry.external_attr = ((stat.S_IFDIR | 0o755) << 16) | 0x10
        archive.writestr(entry, b'')
    add_dir('Payload/')
    for path in sorted(payload.rglob('*')):
        relative = path.relative_to(package).as_posix()
        if path.is_dir():
            add_dir(relative + '/')
        else:
            archive.write(path, relative)
with zipfile.ZipFile(ipa) as archive:
    if archive.testzip() is not None:
        raise SystemExit('IPA ZIP integrity check failed')
    names = archive.namelist()
    if 'Payload/Larp.app/Info.plist' not in names:
        raise SystemExit('IPA is missing Payload/Larp.app/Info.plist')
    packed_info = plistlib.loads(archive.read('Payload/Larp.app/Info.plist'))
    if packed_info.get('CFBundleIdentifier') != expected_id:
        raise SystemExit('Bundle ID changed while packaging')
    if 'Payload/Larp.app/' + executable not in names:
        raise SystemExit('IPA is missing the app executable')
sha = hashlib.sha256(ipa.read_bytes()).hexdigest()
(build / 'Larp-unsigned.ipa.sha256').write_text(f'{sha}  {ipa.name}\n')
print(f'Built: {ipa}')
print(f'SHA-256: {sha}')
PY
