data "yandex_compute_image" "boot_image" {
  family = "container-optimized-image"
}

resource "yandex_compute_instance" "runner" {
  name     = "gitlab-runner"
  hostname = "gitlab-runner"

  platform_id = "standard-v3"

  zone = var.vpc_zone

  resources {
    cores         = 4
    memory        = 4
    core_fraction = 100
  }

  boot_disk {
    mode = "READ_WRITE"
    initialize_params {
      image_id = data.yandex_compute_image.boot_image.id
      size     = 50
      type     = "network-hdd"
    }
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image_id]
  }

  network_interface {
    nat       = true
    subnet_id = var.vpc_subnet_id
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    user-data = templatefile("${path.module}/cloudinit.tftpl", {
      username       = "gitlab-runner"
      ssh_public_key = var.ssh_public_key
    })
  }
}
