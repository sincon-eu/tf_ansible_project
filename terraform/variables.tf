variable "container_count" {
  description = "How many web server containers to provision"
  type        = number
  default     = 3
}

variable "image_name" {
  description = "Base image for the web containers (Ansible will configure them)"
  type        = string
  default     = "ubuntu-sshd:22.04"
}

variable "ssh_port_start" {
  description = "Host port to start mapping container SSH (22) from"
  type        = number
  default     = 2221
}

variable "web_port_start" {
  description = "Host port to start mapping container HTTP (80) from"
  type        = number
  default     = 8081
}

variable "environment" {
  description = "Environment label applied to resources"
  type        = string
  default     = "lab"
}
