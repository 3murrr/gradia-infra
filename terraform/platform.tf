# Default StorageClass for the PostgreSQL volumeClaimTemplate
resource "kubernetes_storage_class_v1" "gp3" {
  metadata {
    name        = "gp3"
    annotations = { "storageclass.kubernetes.io/is-default-class" = "true" }
  }

  storage_provisioner = "ebs.csi.aws.com"
  volume_binding_mode = "WaitForFirstConsumer"
  reclaim_policy      = "Delete"
  parameters          = { type = "gp3", encrypted = "true" }

  depends_on = [module.eks]
}

resource "helm_release" "sealed_secrets" {
  name       = "sealed-secrets"
  repository = "https://bitnami-labs.github.io/sealed-secrets"
  chart      = "sealed-secrets"
  version    = "2.22.0"
  namespace  = "kube-system"

  # The name kubeseal looks for by default
  values = [yamlencode({ fullnameOverride = "sealed-secrets-controller" })]

  depends_on = [module.eks]
}

# Prometheus + Grafana, using the same values file as the local setup
resource "helm_release" "monitoring" {
  name             = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "96.10.0"
  namespace        = "monitoring"
  create_namespace = true
  timeout          = 600

  values = [file("${path.module}/../monitoring/values.yaml")]

  depends_on = [module.eks]
}

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.14"
  namespace        = "argocd"
  create_namespace = true
  timeout          = 600

  depends_on = [module.eks]
}

# Same as argocd/application.yaml: ArgoCD then deploys k8s/base from Git
resource "helm_release" "gradia_app" {
  name       = "gradia-app"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.10"
  namespace  = "argocd"

  values = [yamlencode({
    applications = {
      gradia = {
        namespace = "argocd"
        project   = "default"
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = "main"
          path           = "k8s/base"
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = "gradia"
        }
        syncPolicy = {
          automated   = { prune = true, selfHeal = true }
          syncOptions = ["CreateNamespace=true"]
        }
      }
    }
  })]

  depends_on = [
    helm_release.argocd,
    helm_release.monitoring,
    helm_release.sealed_secrets,
    kubernetes_storage_class_v1.gp3,
  ]
}
