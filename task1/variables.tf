variable "do_token" {
  description = "DigitalOcean API Token"
  sensitive   = true
}

variable "last_name" {
  default = "Vojtiuk"
}

variable "region" {
  default = "fra1" # Франкфурт — найближчий до України [cite: 7]
}