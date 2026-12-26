terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws        = { source = "hashicorp/aws", version = ">= 6.59, < 7.0" }
    helm       = { source = "hashicorp/helm", version = "~> 3.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 2.30" }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = { Project = var.cluster_name, ManagedBy = "terraform" }
  }
}

# Both providers log in to EKS with a short-lived token from the AWS CLI
locals {
  eks_auth = {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region]
  }
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = local.eks_auth.api_version
    command     = local.eks_auth.command
    args        = local.eks_auth.args
  }
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    exec                   = local.eks_auth
  }
}
