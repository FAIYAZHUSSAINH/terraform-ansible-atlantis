locals {
  instances = {
    web-atlantis-01 = {
      machine_type = "e2-small"
    }

    atlantis-01-storage = {
      machine_type = "e2-small"
    }

    atlantis-01-db = {
      machine_type = "e2-medium"
    }
  }
}
resource "google_compute_instance" "vm" {
  for_each = local.instances

  name         = each.key
  machine_type = each.value.machine_type
  zone         = var.zone

  boot_disk {
    device_name = each.key

    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 20
    }
  }

  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    access_config {}
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.public_key_path)))}"
  }

  labels = {
    ansible_lab = "task6-atlantis"
  }

  dynamic "attached_disk" {
    for_each = (
      startswith(each.key, "storage-") ||
      endswith(each.key, "-storage")
    ) ? [1] : []

    content {
      source      = google_compute_disk.storage.id
      device_name = "ansible-data-disk"
    }
  }
}