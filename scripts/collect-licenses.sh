#!/usr/bin/env bash
# Collects the license texts of everything shipped in the image.
# Usage: collect-licenses.sh <upstream checkout> <base image> <output dir>
set -euo pipefail
shopt -s nullglob nocaseglob

upstream="$(cd "$1" && pwd)"
image="$2"
mkdir -p "$3"
out="$(cd "$3" && pwd)"
here="$(cd "$(dirname "$0")/.." && pwd)"

copy_license_files() {  # <source dir> <destination dir>
  local files=("$1"/licen[sc]e* "$1"/notice* "$1"/copying* "$1"/copyright*)
  (( ${#files[@]} )) || return 1
  mkdir -p "$2"
  local f
  for f in "${files[@]}"; do
    if [[ -f "$f" ]]; then install -m 644 "$f" "$2/"; fi
  done
}

cp "${here}/LICENSE" "${here}/NOTICE" "${here}/THIRD_PARTY_NOTICES.md" "${out}/"
copy_license_files "${upstream}" "${out}/outline-server"

# Go: the standard library and each module linked into outline-ss-server.
copy_license_files "$(cd "${upstream}" && go env GOROOT)" "${out}/go/std"
(cd "${upstream}" && CGO_ENABLED=0 go list -deps \
  -f '{{with .Module}}{{.Path}}@{{.Version}}|{{.Dir}}{{end}}' \
  github.com/Jigsaw-Code/outline-ss-server/cmd/outline-ss-server) | sort -u |
while IFS='|' read -r module dir; do
  [[ -n "${module}" ]] || continue
  copy_license_files "${dir}" "${out}/go/${module}" || { echo "No license file for Go module ${module}" >&2; exit 1; }
done

# npm: the server's production dependencies.
(cd "${upstream}" && npm ls --omit=dev --all --parseable -w src/shadowbox 2>/dev/null || true) | sort -u |
while read -r dir; do
  [[ "${dir}" == */node_modules/* && -f "${dir}/package.json" ]] || continue
  name="$(node -p 'const p=require(process.argv[1]+"/package.json"); p.name+"@"+p.version' "${dir}")"
  mkdir -p "${out}/npm/${name}"
  copy_license_files "${dir}" "${out}/npm/${name}" ||
    node -p 'const p=require(process.argv[1]+"/package.json"); JSON.stringify({name:p.name,version:p.version,license:p.license||p.licenses,author:p.author,repository:p.repository},null,2)' \
      "${dir}" > "${out}/npm/${name}/package-license.json"
done

# Prometheus: from the same archive, checked against the hash Outline pins.
taskfile="${upstream}/third_party/Taskfile.yml"
prom_version="$(grep -m1 "VERSION: '" "${taskfile}" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')"
prom_sha="$(grep '"linux/arm64"' "${taskfile}" | grep -oE '[0-9a-f]{64}')"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT
curl -fsSL "https://github.com/prometheus/prometheus/releases/download/v${prom_version}/prometheus-${prom_version}.linux-arm64.tar.gz" -o "${tmp}/prometheus.tar.gz"
echo "${prom_sha}  ${tmp}/prometheus.tar.gz" | sha256sum -c -
mkdir "${tmp}/prometheus"
tar -xzf "${tmp}/prometheus.tar.gz" --strip-components=1 -C "${tmp}/prometheus"
copy_license_files "${tmp}/prometheus" "${out}/prometheus"
for f in "${tmp}"/prometheus/npm_licenses*; do install -m 644 "$f" "${out}/prometheus/"; done

# Node.js and Alpine, as actually installed in the image.
node_version="$(docker run --rm --entrypoint node "${image}" --version)"
mkdir -p "${out}/nodejs"
curl -fsSL "https://raw.githubusercontent.com/nodejs/node/${node_version}/LICENSE" -o "${out}/nodejs/LICENSE"
docker run --rm --entrypoint sh "${image}" -c 'cat /etc/alpine-release; apk list --installed 2>/dev/null | sort' > "${out}/alpine-packages.txt"

echo "Collected $(find "${out}" -type f | wc -l) license files"
