variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "cluster_name" {
  type    = string
  default = "gradia"
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "node_instance_type" {
  type    = string
  default = "t3.large"
}

variable "public_access_cidrs" {
  description = "Who can reach the Kubernetes API, e.g. [\"YOUR.IP.ADDRESS/32\"]"
  type        = list(string)
}

variable "gitops_repo_url" {
  type    = string
  default = "https://github.com/3murrr/gradia-infra.git"
}
