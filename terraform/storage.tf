resource "google_compute_disk" "storage" {
  name = "task6-atlantis-data"
  type = "pd-balanced"
  zone = var.zone
  size = 10
}