#!/bin/bash
set -euo pipefail

ID="${1:-}"
BOOT="http://192.168.100.11:8080/bootstrap"

if [[ ! "$ID" =~ ^salt-web[0-9]{2}$ ]]; then
    echo "Usage: bash bootstrap-minion.sh salt-webXX"
    exit 1
fi

if rpm -q salt-minion >/dev/null 2>&1; then
    echo "Salt Minion already installed. Aborting."
    exit 1
fi

sudo -v

TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
cd "$TMP"

for f in infra-p4.repo INFRA-P4-openEuler INFRA-P4-SaltProject
do
    curl -fsS --max-time 15 -O "$BOOT/$f"
done

sha256sum -c <<'CHECKSUM'
006e79d37c10e74c24df6d07c4efc4176515cec009daa5ed493b06f5b6ef39c1  INFRA-P4-openEuler
a16a8588f74c5b334602b3a7e73123ff9dc716caddf7154287397a5a23565535  infra-p4.repo
36decef986477acb8ba2a1fc4041bcf9f22229ef6c939d0317c9e36a9d142b34  INFRA-P4-SaltProject
CHECKSUM

sudo install -m 0644 INFRA-P4-openEuler INFRA-P4-SaltProject /etc/pki/rpm-gpg/

sudo rpm --import /etc/pki/rpm-gpg/INFRA-P4-openEuler
sudo rpm --import /etc/pki/rpm-gpg/INFRA-P4-SaltProject

sudo dnf -y --setopt=reposdir="$TMP" install salt-minion

sudo mkdir -p /etc/salt/minion.d

sudo tee /etc/salt/minion.d/master.conf >/dev/null <<CONFIG
master: 192.168.100.11
id: $ID
grains:
  role: web
CONFIG

sudo systemctl enable --now salt-minion
systemctl is-active salt-minion

echo "===== Waiting for Minion Public Key ====="

KEY="/etc/salt/pki/minion/minion.pub"

for ((i=0; i<60; i++))
do
    if sudo test -s "$KEY"; then
        break
    fi
    sleep 1
done

if ! sudo test -s "$KEY"; then
    echo "ERROR: Minion public key not ready after 60 seconds" >&2
    exit 1
fi

echo "===== Public Key SHA256 ====="

FP=$(sudo openssl pkey -pubin -in "$KEY" -outform DER | sha256sum | awk '{print $1}')
echo "$FP"

echo "Bootstrap complete. Verify and accept key on Master."
