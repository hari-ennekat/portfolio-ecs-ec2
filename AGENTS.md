# Repository Guidelines — ECS (EC2 Launch Type)

## Project Structure
- `app/` static site via Nginx (Dockerfile).
- `terraform/` ECS cluster (EC2 capacity), ASG, Launch Template, ALB, ACM, Route 53, ECR.
- `Makefile` ecr/build/push/plan/deploy/destroy.

## Build, Test, Run
- Build/Push: `make ecr && make build && make push`.
- Infra: `make init && make plan ENV=dev && make deploy ENV=dev`.
- Verify: ALB HTTPS URL responds with portfolio index.

## Style & Naming
- 2‑space indentation; no tabs.
- Docker: minimal images; healthcheck configured.
- Terraform: `terraform fmt -recursive`; names `portfolio-ec2-<env>`.
- Capacity: use ECS Capacity Providers with managed scaling when possible.

## Testing
- Local: `docker run -p 8080:80 <image>` and open `http://localhost:8080`.
- Infra: `terraform validate` and ensure ASG desired > 0, targets healthy.
- Manual: HTTPS redirect; ALB 200 OK; no 5xx in metrics.

## Commits & PRs
- Prefix: `app:`, `docker:`, `terraform:`, `cluster:`.
- Document changes to capacity/AMI/instance types and scaling policies.
- Attach plan output snippet and a test curl.

## Security & Privacy
- HTTPS via ACM; security groups least‑privilege (ALB 80/443, instances only from ALB).
- EC2 instances use IMDSv2; SSM agent enabled; no SSH by default.
- Secrets via SSM/Secrets Manager; no plaintext in user data.
- Serve static content only; no PII stored.

## Notes
- Cost awareness: prefer burstable instances; scale to zero not possible on EC2.
- Consider moving to Fargate or S3+CloudFront for lowest ops overhead.

## Widely Used Solutions & References
- AWS Quick Start "Amazon ECS with EC2" (ALB + Auto Scaling + Spot) is the baseline enterprise blueprint—mirror its Launch Template and Capacity Provider wiring.
- Large agencies often adapt the "ECS Workshop" pattern (CodePipeline → ECR → ECS on EC2); keep `Makefile` targets compatible with those pipelines.
- Reuse battle-tested modules from `aws-ia/terraform-aws-ecs-service` or `terraform-aws-modules/ecs/aws` when scaling beyond the starter cluster.
- Frontend teams that need OS-level customization (e.g., custom fonts/image tooling) frequently extend this EC2 pattern—document any AMI hardening to ease reuse.
