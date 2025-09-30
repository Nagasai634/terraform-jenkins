provider "google" {
    project = "emerald-spring-465406-s1"
    region = "us-central1"
}

resource "google_compute_instance" "tf_vm_name" {
    name = "jenkins-docker"
    zone = "us-central1-a"
    machine_type = "e2-medium"
    
    boot_disk {
      initialize_params {
        image = "ubuntu-os-cloud/ubuntu-2204-lts"
        size = 20
      }
    }
    
    network_interface {
      network = "default"
      access_config {}
    }
    
    metadata = {
      ssh-keys = "terraform:${file("~/.ssh/id_rsa.pub")}"
    }

    # Set DEBIAN_FRONTEND to noninteractive to avoid prompts
   # metadata_startup_script = "export DEBIAN_FRONTEND=noninteractive"

    provisioner "file" {
      source = "jenkinsanddockerscript.sh"
      destination = "/home/terraform/jenkinsanddockerscript.sh"
      
      connection {
        type = "ssh"
        user = "terraform"
        private_key = file("~/.ssh/id_rsa")
        host = self.network_interface[0].access_config[0].nat_ip
      }
    }

    provisioner "remote-exec" {
        inline = [  
            "sudo chmod +x /home/terraform/jenkinsanddockerscript.sh",
            #"export DEBIAN_FRONTEND=noninteractive",
            "sudo -E /home/terraform/jenkinsanddockerscript.sh",
            "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
        ]
      
        connection {
          type = "ssh"
          user = "terraform"
          private_key = file("~/.ssh/id_rsa")
          host = self.network_interface[0].access_config[0].nat_ip
        }
    }
}

# Output block to get Jenkins admin password
output "jenkins_access_info" {
  value = <<EOT
=== Jenkins Access Information ===
Instance Name: ${google_compute_instance.tf_vm_name.name}
External IP: ${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}
Jenkins URL: http://${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}:8080
Docker App URL: http://${google_compute_instance.tf_vm_name.network_interface[0].access_config[0].nat_ip}:8081
EOT
}
