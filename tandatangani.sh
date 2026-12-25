#!/usr/bin/env bash
# Menandatangani APK. KUNCI_APK berisi "<keystore dalam base64>.<kata sandi>".
# Pemakaian: tandatangani.sh masuk.apk keluar.apk
set -euo pipefail
SIDIK=61da6f4efd46537bed07494ebdb7552ce78475fe3091b10845669fcdc0cc8847
AS=$(ls -d "$ANDROID_HOME"/build-tools/*/ | sort -V | tail -1)
KERJA=$(mktemp -d)
trap 'rm -rf "$KERJA"' EXIT
umask 077
KUNCI=$(printf %s "${KUNCI_APK:?Rahasia KUNCI_APK belum diisi}" | tr -d '[:space:]')
printf %s "${KUNCI%%.*}" | base64 -d > "$KERJA/kunci.p12"
export SANDI=${KUNCI#*.}
"$AS/zipalign" -f -P 16 4 "$1" "$KERJA/rata.apk"
"$AS/apksigner" sign --ks "$KERJA/kunci.p12" --ks-type PKCS12 --ks-key-alias rimpangku --ks-pass env:SANDI --v1-signing-enabled false --out "$2" "$KERJA/rata.apk"
rm -f "$2.idsig"
# Kunci yang keliru membuat pengguna tidak bisa memperbarui aplikasi, jadi hasilnya wajib cocok
"$AS/apksigner" verify --print-certs "$2" | tee "$KERJA/hasil.txt"
grep -q "certificate SHA-256 digest: $SIDIK" "$KERJA/hasil.txt"
