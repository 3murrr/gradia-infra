# Future Work: Gradia on AWS EKS (Terraform)

> This code has **not been deployed or tested on AWS**. It is a readiness plan.

## Local to cloud mapping

```mermaid
flowchart LR
  subgraph Local["Implemented: Kind"]
    A[Kind cluster]
    B[Calico NetworkPolicy]
    C[Local-path storage]
    D[Metrics Server]
  end
  subgraph Cloud["Future: AWS via Terraform"]
    E[VPC + EKS managed nodes]
    F[VPC CNI NetworkPolicy]
    G[EBS gp3 via EBS CSI]
    H[metrics-server EKS add-on]
  end
  A --> E
  B --> F
  C --> G
  D --> H
```

ArgoCD, HPA, Prometheus, Grafana, Sealed Secrets and the manifests in `k8s/base` are reused.

## If it is deployed later
1. `cp terraform.tfvars.example terraform.tfvars` and set your IP.
2. `terraform init && terraform plan && terraform apply`
3. Re-create `k8s/base/sealed-secret.yaml` with `kubeseal` and push it. The current one only decrypts on the cluster whose key sealed it.
4. Make sure the GHCR images are public (no imagePullSecrets are configured).
5. Access the app with port-forward. A load balancer would also need a NetworkPolicy allowing traffic to the frontend.

EKS, EC2, NAT Gateway and EBS are billed. Delete the `gradia` ArgoCD app and the PostgreSQL PVC before `terraform destroy`.
