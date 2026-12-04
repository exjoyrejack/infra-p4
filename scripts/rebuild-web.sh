#!/bin/bash
set -euo pipefail

NODE="${1:-}"

case "$NODE" in
    salt-web01)
        URL="http://192.168.100.31:8008/"
        ;;
    salt-web02)
        URL="http://192.168.100.32:8009/"
        ;;
    salt-web03)
        URL="http://192.168.100.33:9000/"
        ;;
    *)
        echo "Usage: bash rebuild-web.sh salt-web01|salt-web02|salt-web03"
        exit 1
        ;;
esac

date
hostname

echo "===== Automatic Web Rebuild ====="

time sudo salt -t 180 "$NODE" state.apply --state-output=changes

echo "===== Website Verification ====="

curl -fsS --max-time 5 "$URL" | grep '<title>'
