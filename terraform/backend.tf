terraform {
  backend "gcs" {
    bucket = "project-96e2d0e9-5f39-4e1b-a76-atlantis-tfstate"
    prefix = "task6"
  }
}
