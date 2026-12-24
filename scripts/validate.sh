#!/usr/bin/env bash
set -euo pipefail

ACTIONLINT_VERSION="1.7.4"
ACTIONLINT_SHA256="fc0a6886bbb9a23a39eeec4b176193cadb54ddbe77cdbb19b637933919545395"
BIN_DIR="${HOME}/.local/bin"
ACTIONLINT="${BIN_DIR}/actionlint"

install_actionlint() {
  echo "Installing actionlint ${ACTIONLINT_VERSION}…"
  mkdir -p "${BIN_DIR}"
  local archive="/tmp/actionlint_${ACTIONLINT_VERSION}.tar.gz"
  curl -fsSL \
    "https://github.com/rhysd/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_linux_amd64.tar.gz" \
    -o "${archive}"
  echo "${ACTIONLINT_SHA256}  ${archive}" | sha256sum -c -
  tar -xzf "${archive}" -C "${BIN_DIR}" actionlint
  chmod +x "${ACTIONLINT}"
}

if ! command -v actionlint > /dev/null 2>&1; then
  if [ ! -x "${ACTIONLINT}" ]; then
    install_actionlint
  fi
  export PATH="${BIN_DIR}:${PATH}"
fi

echo "==> actionlint $(actionlint --version)"
actionlint .github/workflows/*.yml
echo "==> all workflows pass"
