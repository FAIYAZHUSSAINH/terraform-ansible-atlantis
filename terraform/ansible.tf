resource "terraform_data" "configure_vms" {

  triggers_replace = {
    instances = {
      for name, vm in google_compute_instance.vm :
      name => vm.instance_id
    }

    storage_disk = google_compute_disk.storage.id
  }

  provisioner "local-exec" {

    working_dir = "${path.module}/../ansible"

    interpreter = ["/bin/bash", "-c"]

    environment = {
      EXPECTED_HOSTS = join(",", keys(google_compute_instance.vm))
    }

    command = <<-EOT
      set -euo pipefail

      unset ANSIBLE_CONFIG

      ansible-galaxy collection install -r requirements.yml -p ./collections

      ansible-inventory -i inventory.gcp_compute.yml --list |
        python3 -c '
      import json, os, sys
      inventory = json.load(sys.stdin)
      expected = set(os.environ["EXPECTED_HOSTS"].split(","))
      discovered = set(inventory["_meta"]["hostvars"])
      if not expected.issubset(discovered):
          sys.exit("Missing expected VMs in dynamic inventory")
      for host in expected:
          matches = sum(host in inventory.get(g, {}).get("hosts", []) for g in ("web", "storage", "database"))
          if matches != 1:
              sys.exit("Invalid role grouping for " + host)
      '

      ansible-playbook -i inventory.gcp_compute.yml sequential.yml --limit "$EXPECTED_HOSTS"
    EOT
  }
}