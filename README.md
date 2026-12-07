# ios-ci

Pipeline iOS build-only: GitHub macOS runner -> `.ipa` unsigned -> Sideloadly / SideStore / LiveContainer.

## Cara pakai
1. Push repo ini ke GitHub (**public** = macOS runner unlimited gratis; private = ~200 menit macOS/bln).
2. Tiap push ke `main`: workflow `ios-ipa` jalan, hasil di tab **Actions** -> artifact `App-unsigned-ipa`.
3. Download `App-unsigned.ipa` -> buka di SideStore / LiveContainer.

## Tanpa signing di CI (sengaja)
`CODE_SIGNING_ALLOWED=NO`. Sertifikat cuma ada di HP (SideStore). Tidak ada secret di repo.

## Ganti app
- Nama & bundle id: `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`, `CFBundleDisplayName`).
- Kode: `Sources/`.
- Target iOS: `options.deploymentTarget.iOS`.

## Batas yang perlu diingat
- App di LiveContainer: tanpa push notification, extension/widget bisa gagal, keychain namespace beda.
- Repo public = gratis; private kena kuota ~200 menit macOS/bulan.
