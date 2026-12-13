#!/bin/bash
# Usage: get-link.sh <user@host> <local_port>
# 1. SSH to the Pi and run: docker exec -it hermes hermes dashboard --skip-build
#    (inside `script` so -it gets a real terminal, as when typed by hand)
# 2. The output has 2 links: skip the 1st (?profile=default), take the 2nd (/webapp/launch#ticket=...)
# 3. Make sure the SSH tunnel is up, then print the link at once (the ticket lasts 30 s).
# Prints "NOURL" + the output when no 2nd link shows up.
target="$1"; port="$2"
out="$(mktemp -t hermes-link)"
nohup ssh -o BatchMode=yes -o ConnectTimeout=8 "$target" \
  "script -qefc 'docker exec -it hermes hermes dashboard --skip-build' /dev/null" \
  >"$out" 2>&1 </dev/null &
sshpid=$!

clean() { tr -d '\000' < "$out" | sed -E $'s/\x1b\\[[0-9;?]*[A-Za-z]//g; s/\r//g'; }
second_link() { clean | grep -oE 'https?://[^[:space:]"<>]+' | sed -n 2p; }
tunnel_up() { lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; }

url=""
for _ in $(seq 1 450); do            # up to 90 s, checking every 0.2 s
  url="$(second_link)"
  [ -n "$url" ] && break
  kill -0 "$sshpid" 2>/dev/null || { url="$(second_link)"; break; }
  sleep 0.2
done

if [ -z "$url" ]; then
  echo "NOURL"; clean | tail -15
else
  if ! tunnel_up; then
    ssh -f -N -o BatchMode=yes -o ConnectTimeout=8 -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 \
      -L "$port:127.0.0.1:$port" "$target" 2>/dev/null
    for _ in $(seq 1 25); do tunnel_up && break; sleep 0.2; done
  fi
  echo "$url" | sed -E "s#^https?://[^/]+#http://127.0.0.1:${port}#"
fi
{ date; clean | sed -E "s/ticket=[^&[:space:]]+/ticket=REDACTED/g"; echo "link-found: ${url:+yes}"; } \
  > "$HOME/Library/Logs/hermes-dashboard.log" 2>/dev/null
rm -f "$out"
