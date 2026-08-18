variable "service_account_key_file" {
  type        = string
  default     = "/home/Ollrins/key.json"
}

variable "ssh_public_key" {
  type        = string
  default     = "/home/Ollrins/key.pub"
}

variable "ssh_user" {
  type        = string
  default     = "Ollrins"
}

variable "cloud_id" {
  type        = string
}

variable "folder_id" {
  type        = string
}

variable "zone" {
  type        = string
  default     = "ru-central1-b"
}

variable "nat_image_id" {
  description = "Image ID for NAT instance"
  type        = string
  default     = "fd80mrhj8fl2oe87o4e1"
}

variable "vm_image_id" {
  description = "Image ID for VMs (e.g., Rocky Linux 9)"
  type        = string
  default     = "fd828j3n8sa03unu5arm"
}

variable "public_subnet_cidr" {
  type        = string
  default     = "192.168.10.0/24"
}

variable "private_subnet_cidr" {
  type        = string
  default     = "192.168.20.0/24"
}

variable "disk_size" {
  type        = number
  default     = 15
}

variable "preemptible" {
  type        = bool
  default     = true
}
