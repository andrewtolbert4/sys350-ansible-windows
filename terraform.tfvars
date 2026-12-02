# terraform.tfvars: Student B (atolbert)

student_name = "atolbert"

# Docker segments. Each becomes atolbert-NAME-net
networks = ["devops", "internal", "web"]

# KVM NAT subnet third octet. Student B uses 51.
corp_octet = 51

# services and vms are added in Lessons 4-6
services = {
  gitea = {
    image   = "gitea/gitea:latest"
    network = "devops"
    ports   = [{ internal = 3000, external = 4000 }]
  }
  drawio = {
    image   = "jgraph/drawio:latest"
    network = "devops"
    ports   = [{ internal = 8080, external = 4001 }]
  }
  vaultwarden = {
    image   = "vaultwarden/server:latest"
    network = "internal"
    ports   = [{ internal = 80, external = 4002 }]
    env = {
      ADMIN_TOKEN                    = "sys350-lab-token"
      I_REALLY_WANT_VOLATILE_STORAGE = "true"
    }
  }
  stirlingpdf = {
    image   = "frooodle/s-pdf:latest"
    network = "internal"
    ports   = [{ internal = 8080, external = 4003 }]
  }
  privatebin = {
    image   = "privatebin/nginx-fpm-alpine:latest"
    network = "internal"
    ports   = [{ internal = 8080, external = 4004 }]
  }
  mysql = {
    image   = "mysql:8.0"
    network = "web"
    ports   = [{ internal = 3306, external = 4006 }]
    env = {
      MYSQL_ROOT_PASSWORD = "rootpass"
      MYSQL_DATABASE      = "wordpress"
      MYSQL_USER          = "wpuser"
      MYSQL_PASSWORD      = "wppass"
    }
  }
  wordpress = {
    image   = "wordpress:latest"
    network = "web"
    ports   = [{ internal = 80, external = 4007 }]
    env = {
      WORDPRESS_DB_HOST     = "atolbert-mysql"
      WORDPRESS_DB_USER     = "wpuser"
      WORDPRESS_DB_PASSWORD = "wppass"
      WORDPRESS_DB_NAME     = "wordpress"
    }
  }

  # Self-hosted apps from selfh.st/apps
  ittools = {
    image   = "corentinth/it-tools:latest"
    network = "devops"
    ports   = [{ internal = 80, external = 4005 }]
  }
  excalidraw = {
    image   = "excalidraw/excalidraw:latest"
    network = "internal"
    ports   = [{ internal = 80, external = 4008 }]
  }
}
# Actual image filenames on cncs206
win_server_image_path = "/opt/images/win2k25.qcow2"
win11_image_path      = "/opt/images/win11.qcow2"

vms = {
  "atolbert-win-srv" = {
    os = "win-server"
  }
  "atolbert-win11" = {
    os = "win11"
  }
  "atolbert-ubuntu-srv" = {
    os        = "ubuntu-server"
    memory_mb = 2048
    vcpu      = 1
  }
}

# Windows VM addresses (DHCP leases on atolbert-corp-lan), fed to the inventory
dc_ip     = "192.168.51.102"
client_ip = "192.168.51.196"
