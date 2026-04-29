# Maintainer: Ryan Hughes <ryan@heyoodle.com>
pkgname=codexbar-waybar
pkgver=0.1.0
pkgrel=1
pkgdesc='Waybar module for CodexBar Codex and Claude usage'
arch=('any')
url='https://github.com/heyoodle/codexbar-waybar'
license=('MIT')
depends=('bash' 'coreutils' 'jq' 'python' 'waybar')
optdepends=(
  'codexbar: required to fetch Codex/Claude usage data'
  'xdg-terminal-exec: generic terminal launcher for click action'
  'libnotify: notification fallback for click action'
)
install='codexbar-waybar.install'
source=()
sha256sums=()

package() {
  install -Dm755 "$startdir/bin/codexbar-waybar" "$pkgdir/usr/bin/codexbar-waybar"
  install -Dm755 "$startdir/bin/codexbar-waybar-open" "$pkgdir/usr/bin/codexbar-waybar-open"
  install -Dm755 "$startdir/bin/codexbar-waybar-install" "$pkgdir/usr/bin/codexbar-waybar-install"
  ln -s codexbar-waybar-install "$pkgdir/usr/bin/codexbar-waybar-uninstall"

  install -Dm644 "$startdir/share/codexbar-waybar/waybar-tooltip.jq" \
    "$pkgdir/usr/share/codexbar-waybar/waybar-tooltip.jq"
  install -Dm644 "$startdir/share/waybar/codexbar.jsonc" \
    "$pkgdir/usr/share/codexbar-waybar/waybar/codexbar.jsonc"
  install -Dm644 "$startdir/share/waybar/codexbar.css" \
    "$pkgdir/usr/share/codexbar-waybar/waybar/codexbar.css"

  install -Dm644 "$startdir/README.md" "$pkgdir/usr/share/doc/codexbar-waybar/README.md"
  install -Dm644 "$startdir/LICENSE" "$pkgdir/usr/share/licenses/codexbar-waybar/LICENSE"
}
