terraform {
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

# Start Minikube if not running
resource "null_resource" "start_minikube" {
  provisioner "local-exec" {
    command = <<-EOT
      if ! minikube status > /dev/null 2>&1; then
        minikube start --driver=docker --container-runtime=docker
      fi
    EOT
  }
}

# Configure kubectl context
resource "null_resource" "configure_kubectl" {
  depends_on = [null_resource.start_minikube]
  
  provisioner "local-exec" {
    command = "kubectl config use-context minikube"
  }
}

# Create namespace
resource "null_resource" "create_namespace" {
  depends_on = [null_resource.configure_kubectl]
  
  provisioner "local-exec" {
    command = "kubectl create namespace blue-green || true"
  }
}

output "minikube_ip" {
  value = "Run 'minikube ip' to get cluster IP"
}

output "service_url" {
  value = "Access app at: http://$(minikube ip):30080"
}