terraform {
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 2.32" }
    helm       = { source = "hashicorp/helm",       version = "~> 2.13" }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes { config_path = "~/.kube/config" }
}

resource "kubernetes_namespace" "ns" {
  for_each = toset(["argocd","dev","stage","prod","monitoring"])
  metadata { name = each.value }
}

resource "helm_release" "argocd" {
  name       = "argo-cd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace.ns["argocd"].metadata[0].name
  version    = "6.7.19"
  set {
    name  = "server.service.type"
    value = "ClusterIP"
  }
}

resource "helm_release" "kps" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.ns["monitoring"].metadata[0].name
  version    = "65.4.1"
  values = [ yamlencode({ grafana = { adminPassword = "admin", service = { type = "ClusterIP" } } }) ]
  depends_on = [helm_release.argocd]
}
