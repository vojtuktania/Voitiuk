terraform {
  # Ми прибрали блок backend "s3", щоб ініціалізація пройшла локально
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

# Налаштування провайдера DigitalOcean
provider "digitalocean" {
  token             = var.do_token
  spaces_access_id  = "DO00WU77JTLPNM39XZZV"
  spaces_secret_key = "VJtMiA1rK7oKiNV7cNYDhjrSfptiFyWLa6b4zck67uE"
}

# 1. VPC (Мережа) — змінено діапазон, щоб не було конфліктів
resource "digitalocean_vpc" "vpc" {
  name     = "${var.last_name}-vpc"
  region   = var.region
  ip_range = "10.10.11.0/24"
}

# 2. Створення Droplet (Сервер для Minikube)
resource "digitalocean_droplet" "node" {
  name     = "${var.last_name}-node"
  region   = var.region
  size     = "s-2vcpu-4gb"         # Рекомендовано для Kubernetes
  image    = "ubuntu-24-04-x64"    # Ubuntu 24.04
  vpc_uuid = digitalocean_vpc.vpc.id
}

# 3. Налаштування Firewall (Захист)
resource "digitalocean_firewall" "fw" {
  name        = "${var.last_name}-firewall"
  droplet_ids = [digitalocean_droplet.node.id]

  # SSH
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0"]
  }

  # HTTP/HTTPS
  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0"]
  }

  # Порти для завдання 8000-8003
  inbound_rule {
    protocol         = "tcp"
    port_range       = "8000-8003"
    source_addresses = ["0.0.0.0/0"]
  }

  # Дозволити весь вихідний трафік
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0"]
  }
}

# 4. Сховище (Bucket) — назва тільки маленькими літерами
resource "digitalocean_spaces_bucket" "bucket" {
  name   = "vojtiuk-storage-final"
  region = var.region
}

# Вивід IP-адреси для підключення
output "droplet_ip" {
  value = digitalocean_droplet.node.ipv4_address
}