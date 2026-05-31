output "container_names" {
  description = "Names of all provisioned web containers"
  value       = [for c in docker_container.web : c.name]
}

output "web_endpoints" {
  description = "Host URLs where each container's nginx will be reachable"
  value = {
    for name, cfg in local.containers :
    name => "http://localhost:${cfg.web_port}"
  }
}

output "ssh_endpoints" {
  description = "SSH access per container (used by Ansible)"
  value = {
    for name, cfg in local.containers :
    name => "ssh root@localhost -p ${cfg.ssh_port}"
  }
}

output "inventory_path" {
  description = "Where the Ansible inventory was written"
  value       = local_file.ansible_inventory.filename
}
