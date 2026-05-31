#!/usr/bin/env bash
# Orchestrates the full flow: build base image -> terraform provisions
# containers + writes inventory -> ansible configures them.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEY_DIR="${ROOT}/ansible/keys"
KEY="${KEY_DIR}/lab_key"

echo "==> 1. Generate SSH keypair (if missing)"
mkdir -p "${KEY_DIR}"
if [[ ! -f "${KEY}" ]]; then
    ssh-keygen -t ed25519 -f "${KEY}" -N "" -C "tf-ansible-lab"
    echo "    keypair created at ${KEY}"
else
    echo "    keypair already exists, reusing"
fi
PUBKEY="$(cat "${KEY}.pub")"

echo "==> 2. Build base image (Ubuntu + sshd + python3)"
docker build \
    --build-arg SSH_PUBKEY="${PUBKEY}" \
    -t ubuntu-sshd:22.04 \
    "${ROOT}/docker-base"

echo "==> 3. Terraform: provision containers + generate inventory"
cd "${ROOT}/terraform"
terraform init -input=false
terraform apply -auto-approve
terraform output

echo "==> 4. Wait for SSH to come up"
sleep 5

echo "==> 5. Ansible: configure the web servers"
cd "${ROOT}/ansible"
chmod 600 "${KEY}"
ansible-playbook site.yml

echo "==> 6. Verify"
cd "${ROOT}/terraform"
echo "    Endpoints:"
terraform output -json web_endpoints | python3 -c 'import sys,json; [print(f"      {k}: {v}") for k,v in json.load(sys.stdin).items()]'
echo ""
echo "==> Done. Try: curl \$(cd terraform && terraform output -json web_endpoints | python3 -c 'import sys,json; print(list(json.load(sys.stdin).values())[0])')"
