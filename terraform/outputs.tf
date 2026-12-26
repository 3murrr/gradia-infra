output "configure_kubectl" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "open_frontend" {
  value = "kubectl -n gradia port-forward svc/frontend 8080:8080"
}
