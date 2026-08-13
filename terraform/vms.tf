data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_disk" "boot" {
  for_each = var.vms

  name     = "${each.key}-boot-disk"
  type     = "network-hdd"
  zone     = var.zone
  size     = each.value.disk_size
  image_id = data.yandex_compute_image.ubuntu.id
}

resource "yandex_compute_instance" "vm" {
  for_each = var.vms

  name        = each.key
  hostname    = each.key
  description = each.value.description
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores         = each.value.cores
    memory        = each.value.memory
    core_fraction = each.value.core_fraction
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot[each.key].id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = each.value.public_ip
    security_group_ids = [yandex_vpc_security_group.sg.id]
  }

  metadata = {
    ssh-keys = "${var.vm_user}:${file(pathexpand("~/.ssh/id_ed25519.pub"))}"
  }
}
