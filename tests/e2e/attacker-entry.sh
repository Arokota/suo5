#!/bin/bash
set -e

apt-get update -qq && apt-get install -y -qq proxychains4 curl > /dev/null 2>&1

cat > /etc/proxychains4.conf <<EOF
strict_chain
proxy_dns
[ProxyList]
socks5 172.30.0.10 1080
EOF

echo "=== SUO5 E2E INTEGRATION TEST ==="
echo "[attacker] proxychains configured, running tests..."

PASS=0
FAIL=0

run_test() {
  local desc="$1"
  shift
  echo -n "[test] $desc ... "
  if "$@" > /tmp/test_output 2>&1; then
    echo "PASS"
    PASS=$((PASS + 1))
  else
    echo "FAIL"
    cat /tmp/test_output
    FAIL=$((FAIL + 1))
  fi
}

# Test 1: Can we reach the internal target through the tunnel?
run_test "curl internal-target via proxychains" \
  proxychains4 -q curl -sf --max-time 15 http://internal-target/

# Test 2: Verify the response contains nginx default page content
run_test "response body contains expected nginx content" \
  bash -c 'proxychains4 -q curl -sf --max-time 15 http://internal-target/ | grep -qi "welcome to nginx"'

# Test 3: Verify we CANNOT reach internal-target directly (no tunnel)
run_test "direct access to internal-target fails (expected)" \
  bash -c '! curl -sf --max-time 5 http://internal-target/ 2>/dev/null'

# Test 4: DNS resolution through the tunnel
run_test "DNS resolution through tunnel" \
  proxychains4 -q curl -sf --max-time 15 http://internal-target:80/

echo ""
echo "=== RESULTS: $PASS passed, $FAIL failed ==="

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi

echo "[attacker] all tests passed!"
