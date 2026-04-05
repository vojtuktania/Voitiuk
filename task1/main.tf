terraform {
  # 1. Налаштування хмарного збереження стану (tfstate)
  backend "s3" {
    endpoints = {
      s3 = "https://fra1.digitaloceanspaces.com" # Додано https та новий синтаксис
    }
    bucket = "voitiuk-backet"                  # Переконайся, що назва бакета в DO збігається
    region = "us-east-1"                       # Для Spaces це значення за замовчуванням
    key    = "task1/terraform.tfstate"

    # Параметри для сумісності DigitalOcean та S3
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    use_path_style             = true
  }

  # Визначення необхідних провайдерів
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

# Налаштування провайдера (токен береться зі змінних)
provider "digitalocean" {
  token = var.do_token
}

# 1. Створення VPC (Мережа)
resource "digitalocean_vpc" "vpc" {
  name     = "${var.last_name}-vpc"
  region   = var.region            # fra1
  ip_range = "10.10.10.0/24"       # Чітко за завданням
}

# 2. Створення Droplet (Віртуальна машина)
resource "digitalocean_droplet" "node" {
  name     = "${var.last_name}-node"
  region   = var.region
  size     = "s-2vcpu-4gb"         # Відповідає вимогам для Minikube/K8s
  image    = "ubuntu-24-04-x64"    # Ubuntu 24
  vpc_uuid = digitalocean_vpc.vpc.id
}

# 3. Налаштування Firewall (Фаєрвол)
resource "digitalocean_firewall" "fw" {
  name        = "${var.last_name}-firewall"
  droplet_ids = [digitalocean_droplet.node.id]

  # Вхідні підключення
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0"]
  }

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

  # Порти 8000-8003 згідно з ТЗ
  inbound_rule {
    protocol         = "tcp"
    port_range       = "8000-8003"
    source_addresses = ["0.0.0.0/0"]
  }

  # Вихідні підключення (всі порти)
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0"]
  }
}

# 4. Сховище для об'єктів (Bucket)
resource "digitalocean_spaces_bucket" "bucket" {
  name   = "${var.last_name}-bucket"
  region = var.region
}