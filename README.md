# Portfolio on ECS (EC2 Launch Type)

Static portfolio served through Nginx inside ECS tasks that run on EC2 instances managed via Auto Scaling and capacity providers. Terraform provisions the entire stack: networking, security controls, Application Load Balancer with HTTPS, ACM certs, Route 53 records, and an ECR repository.

## Prerequisites

- Docker 24+
- Terraform >= 1.5
- AWS CLI v2 configured with credentials and an IAM user/role that can manage VPC, ECS, EC2, ALB, ACM, Route 53, and ECR resources.
- Verified Route 53 hosted zone that can create the portfolio subdomain.

## Make Targets

```bash
make ecr                                # create or verify the ECR repository
make build IMAGE_TAG=v1                 # build Docker image from app/ and tag with IMAGE_TAG (default latest)
make push IMAGE_TAG=v1                  # push tagged image to ECR (runs `make login`)
make init                               # terraform init inside terraform/
make plan ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123
make deploy ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123
make destroy ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123
make fmt                                # terraform fmt -recursive
make validate                           # terraform validate
```

Variables used across targets:

- `ENV` (default `dev`) feeds Terraform's `environment` variable and final resource prefix `portfolio-ec2-<env>`.
- `PROJECT_NAME` (default `portfolio`) lets you create sibling stacks (e.g., `PROJECT_NAME=marketing` → `marketing-ec2-dev`).
- `DOMAIN` and `HOSTED_ZONE_ID` must refer to an existing Route 53 hosted zone; ACM DNS validation records will be created automatically.
- `IMAGE_TAG` chooses which image tag to push/deploy; `deploy` consumes it indirectly through Terraform (`container_image_tag` variable).

## Architecture Highlights

- **Networking:** Dedicated VPC (`10.20.0.0/16`) with public subnets for ALB and private subnets for ECS tasks. Single NAT gateway keeps instances private while allowing ECR/SSM access.
- **Security:** Security-groups enforce least privilege (ALB exposes 80/443, ECS tasks only accept traffic from that ALB). Launch template requires IMDSv2 and auto-starts the SSM agent.
- **Capacity:** Auto Scaling group of burstable instances (`t3.small` default) is wrapped by an ECS capacity provider with managed scaling enabled (targeting 75% utilization).
- **Observability:** ECS task logs stream to CloudWatch Logs (`/ecs/portfolio-ec2-<env>`), ALB health checks target `/healthz`.
- **HTTPS:** ACM issues a certificate for `DOMAIN`; listener 80 redirects to 443. Route 53 creates an alias A record that points at the ALB DNS name.

## Local Verification

```bash
IMAGE=portfolio-local:test
docker build -t "${IMAGE}" app
docker run --rm -p 8080:80 "${IMAGE}"
curl -i http://localhost:8080/healthz
```

After deploying, validate the ALB:

```bash
alb_dns=$(terraform -chdir=terraform output -raw alb_dns_name)
curl -I "https://${alb_dns}"        # expect HTTP/1.1 200
curl -I "http://${alb_dns}" -L      # expect redirect to HTTPS
```

## Terraform Inputs

Override default variables through CLI flags (already wired in the Make targets) or a `terraform.tfvars` file:

```hcl
environment        = "prod"
domain_name        = "portfolio.example.com"
hosted_zone_id     = "Z123EXAMPLE"
instance_type      = "t3.micro"
desired_capacity   = 2
service_desired_count = 2
container_image_tag = "v1"
tags = {
  Owner = "web-team"
}
```

> 💡 Instance/user data never contains secrets; leverage SSM Parameter Store or AWS Secrets Manager for runtime configuration if the static site grows into a dynamic workload.
