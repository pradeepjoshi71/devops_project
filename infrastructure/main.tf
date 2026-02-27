# 1. Providers
terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
    }
  }
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

# 2. The missing Namespace block!
resource "kubernetes_namespace" "data" {
  metadata {
    name = "data"
  }
}

# 3. Redis Database
resource "helm_release" "redis" {
  name       = "redis"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "redis"
  namespace  = kubernetes_namespace.data.metadata[0].name
  
  set {
    name  = "architecture"
    value = "standalone"
  }
  set {
    name  = "auth.enabled"
    value = "false" 
  }
}

# 4. PostgreSQL Database
resource "helm_release" "postgresql" {
  name       = "postgres"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "postgresql"
  namespace  = kubernetes_namespace.data.metadata[0].name

  set {
    name  = "auth.postgresPassword"
    value = "telemetryadmin"
  }
  set {
    name  = "auth.database"
    value = "telemetrydb"
  }
}