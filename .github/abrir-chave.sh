#!/usr/bin/env bash
# Lê o segredo CHAVE_SCANNER ("senha:chave em base64") e deixa a chave pronta para o Gradle.
set -euo pipefail

if [ -z "${CHAVE:-}" ]; then
  echo "::error::Falta o segredo CHAVE_SCANNER. Veja 'Assinatura do APK' no README."
  exit 1
fi
# tira espaços e quebras de linha que o copiar e colar pode trazer
CHAVE=$(printf '%s' "$CHAVE" | tr -d '[:space:]')
SENHA="${CHAVE%%:*}"
echo "::add-mask::$SENHA"
echo "::add-mask::${CHAVE#*:}"

ARQUIVO="$RUNNER_TEMP/scanner.p12"
umask 077
printf '%s' "${CHAVE#*:}" | base64 -d > "$ARQUIVO" || { echo "::error::O segredo CHAVE_SCANNER foi colado incompleto."; exit 1; }
SENHA="$SENHA" keytool -list -storetype pkcs12 -keystore "$ARQUIVO" -storepass:env SENHA -alias scanner > /dev/null 2>&1 ||
  { echo "::error::O segredo CHAVE_SCANNER não abre. Copie a linha inteira de novo."; exit 1; }

{
  echo "SCANNER_CHAVE_ARQUIVO=$ARQUIVO"
  echo "SCANNER_CHAVE_SENHA=$SENHA"
} >> "$GITHUB_ENV"
echo "Chave de assinatura pronta."
