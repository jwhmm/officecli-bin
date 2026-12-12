pkgname=officecli-bin
pkgver=1.0.164
pkgrel=1
pkgdesc="AI-friendly CLI for Office documents (.docx, .xlsx, .pptx) - prebuilt binary"
arch=('x86_64' 'aarch64')
url="https://github.com/iOfficeAI/OfficeCLI"
license=('Apache-2.0')
depends=('glibc' 'gcc-libs')
provides=('officecli')
conflicts=('officecli' 'officecli-sdk')
options=('!strip' '!debug')

source=("LICENSE::https://raw.githubusercontent.com/iOfficeAI/OfficeCLI/v${pkgver}/LICENSE")
source_x86_64=("officecli::${url}/releases/download/v${pkgver}/officecli-linux-x64")
source_aarch64=("officecli::${url}/releases/download/v${pkgver}/officecli-linux-arm64")

sha256sums=('7e282402a5a6db33995fe638bb3fe79013f9884d8f7d15a42e481c1e86aadda1')
sha256sums_x86_64=('5454cafbe0b923c20f2869e72ec8a01783f523e697e73726bf9f61b1a039fdcd')
sha256sums_aarch64=('842e35581e9e5936e23e4f0bb5f458c4a92afe84d2a37462d536d5f75ea06c2a')

package() {
  install -Dm755 "${srcdir}/officecli" "${pkgdir}/usr/bin/officecli"
  install -Dm644 "${srcdir}/LICENSE" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
}
