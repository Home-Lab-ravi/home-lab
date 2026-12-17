terraform {
  required_version = "~> 1.17"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
  }

  # /etc/salon/terraform on the server, see tf.sh
  backend "local" {
    path = "/state/cloudflare.tfstate"
  }
}

# token comes from CLOUDFLARE_API_TOKEN
provider "cloudflare" {}
