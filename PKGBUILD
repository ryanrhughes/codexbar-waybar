# Maintainer: Ryan Hughes <ryan@heyoodle.com>
pkgname=codexbar-waybar
pkgver=0.1.0
pkgrel=1
_codexbar_ver=0.23
pkgdesc='Waybar module for CodexBar Codex and Claude usage'
arch=('x86_64' 'aarch64')
url='https://github.com/heyoodle/codexbar-waybar'
license=('MIT')
depends=('bash' 'coreutils' 'curl' 'gcc-libs' 'glibc' 'jq' 'libxml2-legacy' 'python' 'sqlite' 'waybar')
optdepends=(
  'xdg-terminal-exec: generic terminal launcher for click action'
  'libnotify: notification fallback for click action'
)
provides=("codexbar=${_codexbar_ver}")
conflicts=('codexbar')
options=('!strip' '!debug')
install='codexbar-waybar.install'
source_x86_64=("CodexBarCLI-v${_codexbar_ver}-linux-x86_64.tar.gz::https://github.com/steipete/CodexBar/releases/download/v${_codexbar_ver}/CodexBarCLI-v${_codexbar_ver}-linux-x86_64.tar.gz")
source_aarch64=("CodexBarCLI-v${_codexbar_ver}-linux-aarch64.tar.gz::https://github.com/steipete/CodexBar/releases/download/v${_codexbar_ver}/CodexBarCLI-v${_codexbar_ver}-linux-aarch64.tar.gz")
sha256sums_x86_64=('710c2697672516d7bec15e51b93a6a7bfb8de3056bc0690ad69d5ba6a6ece4e9')
sha256sums_aarch64=('f79e00b911bfb6d0f629c40b4d81c930d590152883d6b7ee415fb9c7060b4770')

package() {
  install -Dm755 "$srcdir/CodexBarCLI" "$pkgdir/usr/lib/codexbar-waybar/CodexBarCLI"
  install -d "$pkgdir/usr/bin"
  ln -s ../lib/codexbar-waybar/CodexBarCLI "$pkgdir/usr/bin/codexbar"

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
