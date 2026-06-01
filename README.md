# Terraform + Ansible Lab

A small, self-contained demo of the standard infrastructure workflow:
**Terraform provisions, Ansible configures.** Terraform brings up a set of
containers and writes out an Ansible inventory describing them; Ansible then
reads that inventory and configures each host. No hand-maintained host lists,
clean separation of concerns.

Runs entirely locally on the Docker provider — no cloud account needed.

## Why this split

- **Terraform** owns *what exists*: the containers, their ports, their labels,
  tracked in state. Declarative, with a plan/apply lifecycle.
- **Ansible** owns *what's inside*: nginx installed, config templated, service
  running. Idempotent, over SSH.
- The **bridge** is a generated inventory file: Terraform knows what it built,
  so it writes the host list rather than having a human keep it in sync.

This mirrors how the two tools are used together in production, just scaled
down to containers instead of VMs.

## Architecture

```
  run.sh
    │
    ├─ 1. ssh-keygen          generate keypair for Ansible -> hosts
    ├─ 2. docker build        base image: Ubuntu + sshd + python3
    ├─ 3. terraform apply     N containers + write ansible/inventory.ini
    └─ 4. ansible-playbook     install + configure nginx on each host

  Terraform                         Ansible
  ─────────                         ───────
  docker_image    ──┐
  docker_container  ├─ for_each ──> inventory.ini ──> webserver role
  local_file       ─┘                                  ├─ install nginx
  (inventory)                                          ├─ template index
                                                       └─ reload handler
```

## Prerequisites

- Docker
- Terraform >= 1.5
- Ansible

## Usage

```bash
./run.sh        # build, provision, configure, verify
./destroy.sh    # tear everything down
```

After `run.sh`, each container runs nginx serving a page that shows facts
gathered by Ansible (hostname, OS, IP, configure time):

```bash
curl http://localhost:8081
curl http://localhost:8082
curl http://localhost:8083
```

## What each part demonstrates

### Terraform (`terraform/`)

- **Providers pinned** in `versions.tf` (docker, local)
- **Terraform cloud config** in `versions.tf` to keep *tfstate remote & locked
- **`for_each` over a computed map** (`local.containers`) rather than `count`,
  giving each container a stable identity — removing the middle one doesn't
  reshuffle the others
- **Variables** for container count, ports, environment label
- **Outputs** exposing endpoints and the inventory path
- **Generated inventory** via `local_file` + a `templatefile`-style heredoc:
  the key bridge to Ansible
- **`depends_on`** ensuring containers exist before the inventory describing
  them is written

### Ansible (`ansible/`)

- **Role structure** (`roles/webserver/`) with `tasks`, `handlers`,
  `templates`, `defaults`
- **Idempotent tasks** — apt, template, service modules that only change on
  difference
- **Handler** that reloads nginx only when the config template changes
  (`notify`)
- **Jinja2 template** using Ansible facts (hostname, OS, IP)
- **`defaults/main.yml`** with overridable variables
- **`ansible.cfg`** so inventory and roles path are picked up automatically

## Tuning

Change the number of hosts:

```bash
cd terraform
terraform apply -var="container_count=5"
```

Override Ansible variables (e.g. site title) by editing
`ansible/roles/webserver/defaults/main.yml` or passing `-e`:

```bash
cd ansible
ansible-playbook site.yml -e "site_title='My Custom Title'"
```
