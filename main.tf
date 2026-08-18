# 1. Создание пустой VPC
resource "yandex_vpc_network" "main" {
  name = "homework-network"
}

# 2. Публичная подсеть
resource "yandex_vpc_subnet" "public" {
  name           = "public"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.public_subnet_cidr]
}

# NAT-инстанс
resource "yandex_compute_instance" "nat-instance" {
  name        = "nat-instance"
  zone        = var.zone
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.nat_image_id
      size     = var.disk_size
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id  = yandex_vpc_subnet.public.id
    ip_address = "192.168.10.254"
    nat        = true # Необходим публичный IP для трансляции трафика из приватной подсети в интернет
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_public_key)}"
  }
}

# Публичная виртуальная машина
resource "yandex_compute_instance" "public-vm" {
  name        = "public-vm"
  zone        = var.zone
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = var.disk_size
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.public.id
    nat       = true
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_public_key)}"
    user-data = templatefile("${path.module}/cloud-init.yaml", {
      hostname       = "public-vm"
      ssh_user       = var.ssh_user
      ssh_public_key = file(var.ssh_public_key)
    })
  }
}

# 3. Приватная подсеть и таблица маршрутизации
resource "yandex_vpc_route_table" "private-rt" {
  name       = "private-rt"
  network_id = yandex_vpc_network.main.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = yandex_compute_instance.nat-instance.network_interface.0.ip_address
  }
}

resource "yandex_vpc_subnet" "private" {
  name           = "private"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.private_subnet_cidr]
  route_table_id = yandex_vpc_route_table.private-rt.id
}

# Приватная виртуальная машина
resource "yandex_compute_instance" "private-vm" {
  name        = "private-vm"
  zone        = var.zone
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = var.disk_size
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.private.id
    nat       = false
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${file(var.ssh_public_key)}"
    user-data = templatefile("${path.module}/cloud-init.yaml", {
      hostname       = "private-vm"
      ssh_user       = var.ssh_user
      ssh_public_key = file(var.ssh_public_key)
    })
  }
}

# Выводы для удобного подключения и проверки
output "nat_instance_ips" {
  value = {
    internal = yandex_compute_instance.nat-instance.network_interface.0.ip_address
    external = yandex_compute_instance.nat-instance.network_interface.0.nat_ip_address
  }
}

output "public_vm_ips" {
  value = {
    internal = yandex_compute_instance.public-vm.network_interface.0.ip_address
    external = yandex_compute_instance.public-vm.network_interface.0.nat_ip_address
  }
}

output "private_vm_internal_ip" {
  value = yandex_compute_instance.private-vm.network_interface.0.ip_address
}
