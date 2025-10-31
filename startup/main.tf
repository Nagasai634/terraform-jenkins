provider "google" {
  project = "emerald-spring-465406-s1"
  region  = "us-central1"
}

resource "google_compute_instance" "tf_vm_name" {
  name         = "jenkins-docker"
  zone         = "us-central1-a"
  machine_type = "e2-medium"

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 20
    }
  }

  network_interface {
    network       = "default"
    access_config {}
  }
 

  metadata_startup_script = file("${path.module}/startup.sh")
}

output "jenkins_access_info" {
  value = <<EOT
=== Jenkins Access Information ===
Instance Name : ${google_compute_instance.tf_vm_name.name}
External IP   : ${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}
Jenkins URL   : http://${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}:8080
Docker App    : http://${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}:8081
EOT
}
