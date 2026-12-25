#!/usr/bin/env bash
# Starts the image and checks that the API, the proxy and metrics really run.
# Usage: smoke-test.sh <image>
set -euo pipefail

image="$1"
name="outline-smoke-$$"
state="$(mktemp -d)"
api_port=18081
cleanup() {
  docker rm -f "${name}" >/dev/null 2>&1 || true
  docker run --rm -v "${state}:/state" --entrypoint sh "${image}" -c 'rm -rf /state/*' || true
  rmdir "${state}" || true
}
fail() { echo "FAIL: $*" >&2; docker logs --tail 40 "${name}" >&2 || true; exit 1; }
trap cleanup EXIT

openssl req -x509 -nodes -days 2 -newkey rsa:2048 -subj /CN=localhost \
  -keyout "${state}/test.key" -out "${state}/test.crt" 2>/dev/null
echo '{"hostname":"127.0.0.1"}' > "${state}/shadowbox_server_config.json"

docker run -d --name "${name}" -p "127.0.0.1:${api_port}:${api_port}" -v "${state}:/state" \
  -e SB_STATE_DIR=/state -e "SB_API_PORT=${api_port}" -e SB_API_PREFIX=smoke \
  -e SB_CERTIFICATE_FILE=/state/test.crt -e SB_PRIVATE_KEY_FILE=/state/test.key \
  "${image}" >/dev/null

api() { curl -fsS --cacert "${state}/test.crt" --max-time 5 "$@"; }
url="https://localhost:${api_port}/smoke"
for _ in $(seq 1 40); do api "${url}/server" >/dev/null 2>&1 && break; sleep 1; done
api "${url}/server" >/dev/null || fail "management API did not start"

key="$(api -X POST "${url}/access-keys")" || fail "could not create an access key"
port="$(sed -E 's/.*"port":([0-9]+).*/\1/' <<<"${key}")"
sleep 2
docker exec "${name}" sh -c "netstat -ltn | grep -q ':${port} '" || fail "proxy is not listening on TCP"
docker exec "${name}" sh -c "netstat -lun | grep -q ':${port} '" || fail "proxy is not listening on UDP"
docker exec "${name}" curl -fsS http://127.0.0.1:9090/-/ready >/dev/null || fail "Prometheus is not ready"
[[ "$(docker exec "${name}" uname -m)" == aarch64 ]] || fail "not an ARM64 image"
[[ "$(docker inspect -f '{{.RestartCount}} {{.State.Running}}' "${name}")" == "0 true" ]] || fail "container is not stable"
echo "PASS: API, access key, TCP and UDP proxy, and Prometheus all work on ARM64"
