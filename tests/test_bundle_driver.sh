#!/bin/bash
# Exercise only the bundler. The privileged installer is inspected, never invoked.
set -euo pipefail
scripts="$(cd "$(dirname "$0")/../scripts" && pwd)"
script="$scripts/bundle_driver.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir resources output bin
name="Karabiner-DriverKit-VirtualHIDDevice-9.0.0.pkg"

# Reject the old online fallback even if it is in a branch the tests do not run.
if grep -En '(^|[^[:alnum:]_])(curl|wget)([^[:alnum:]_]|$)|PKG_URL|https://' \
     "$script" "$scripts/install_vhid.sh"; then
  echo "FAIL: driver scripts must use only local packages" >&2
  exit 1
fi

expect_rejection() {
  if bash "$script" output >bundle.log 2>&1; then
    echo "FAIL: expected packaging to fail with '$1'" >&2
    exit 1
  fi
  grep -Fq "$1" bundle.log || { cat bundle.log >&2; exit 1; }
  [[ ! -e "output/$name" ]]
  ! compgen -G 'output/.driver.*' >/dev/null || exit 1
}

# Production bundles require the driver. CI can omit it but cannot skip verification.
unset SKIP_BUNDLE_PKG
expect_rejection "Offline build requires $name"
export SKIP_BUNDLE_PKG=1
bash "$script" output
[[ ! -e "output/$name" ]]
touch "resources/$name"
expect_rejection "SHA-256 mismatch"
rm "resources/$name"
unset SKIP_BUNDLE_PKG

# Stand-ins exercise signature errors and successes with local fixtures.
cat > bin/shasum <<'EOF'
#!/bin/bash
[[ "$1" == "-a" && "$2" == "256" && -f "$3" ]] || exit 1
echo "854caad5ccd5bbcd06614bb7421b2202f328816cc3a14cb0a7fbb80c680fcc24  $3"
EOF
cat > bin/pkgutil <<'EOF'
#!/bin/bash
[[ "$1" == "--check-signature" ]] || exit 1
case "$(cat "$2")" in
  signed) team=G43BCU2T37 ;;
  badteam) team=WRONGTEAM0 ;;
  *) exit 1 ;;
esac
echo "Status: signed by a developer certificate issued by Apple for distribution"
echo "1. Developer ID Installer: Test ($team)"
EOF
chmod +x bin/shasum bin/pkgutil
export PATH="$work/bin:$PATH"

# A bad preferred package must not silently fall through to the repository root.
echo signed > "$name"
echo invalid > "resources/$name"
expect_rejection "signature check failed"
echo badteam > "resources/$name"
expect_rejection "not signed by expected Developer ID Installer"
echo signed > "resources/$name"
bash "$script" output
cmp "resources/$name" "output/$name"

# Check both rejection and successful fallback for a root-only package.
rm "resources/$name" "output/$name"
echo badteam > "$name"
expect_rejection "not signed by expected Developer ID Installer"
echo signed > "$name"
bash "$script" output
cmp "$name" "output/$name"
! compgen -G 'output/.driver.*' >/dev/null || exit 1
echo "  [PASS] Offline driver packaging, SHA-256 and Developer ID Installer checks"
