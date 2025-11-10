SHELL := /bin/bash
empty :=
space := $(empty) $(empty)
.RECIPEPREFIX := $(space)

PROJECT_NAME ?= portfolio
ENV ?= dev
AWS_REGION ?= us-east-1
IMAGE_TAG ?= latest
AWS_ACCOUNT_ID ?= $(shell aws sts get-caller-identity --query Account --output text 2>/dev/null)
NAME_PREFIX := $(PROJECT_NAME)-ec2-$(ENV)

ifeq ($(strip $(AWS_ACCOUNT_ID)),)
ECR_REGISTRY :=
ECR_URI := $(NAME_PREFIX):$(IMAGE_TAG)
else
ECR_REGISTRY := $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com
ECR_URI := $(ECR_REGISTRY)/$(NAME_PREFIX):$(IMAGE_TAG)
endif
TF_DIR := terraform
DOMAIN ?=
HOSTED_ZONE_ID ?=
TF_VARS := -var="project_name=$(PROJECT_NAME)" \
  -var="environment=$(ENV)" \
  -var="domain_name=$(DOMAIN)" \
  -var="hosted_zone_id=$(HOSTED_ZONE_ID)" \
  -var="aws_region=$(AWS_REGION)" \
  -var="container_image_tag=$(IMAGE_TAG)"

.PHONY: ecr build push login init plan deploy destroy fmt validate

ecr:
  @if [ -z "$(AWS_ACCOUNT_ID)" ]; then \
    echo "AWS credentials not found. Configure AWS CLI before running make"; \
    exit 1; \
  fi
  @aws ecr describe-repositories --repository-names $(NAME_PREFIX) --region $(AWS_REGION) >/dev/null 2>&1 || \
    aws ecr create-repository --repository-name $(NAME_PREFIX) --image-scanning-configuration scanOnPush=true --region $(AWS_REGION)

build:
  docker build -t $(ECR_URI) app

login:
  @if [ -z "$(AWS_ACCOUNT_ID)" ]; then \
    echo "AWS credentials not found. Configure AWS CLI before running make"; \
    exit 1; \
  fi
  aws ecr get-login-password --region $(AWS_REGION) | docker login --username AWS --password-stdin $(ECR_REGISTRY)

push: login
  docker push $(ECR_URI)

init:
  terraform -chdir=$(TF_DIR) init

plan:
  @if [ -z "$(DOMAIN)" ] || [ -z "$(HOSTED_ZONE_ID)" ]; then \
    echo "DOMAIN and HOSTED_ZONE_ID must be provided, e.g. make plan ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123"; \
    exit 1; \
  fi
  terraform -chdir=$(TF_DIR) plan $(TF_VARS)

deploy:
  @if [ -z "$(DOMAIN)" ] || [ -z "$(HOSTED_ZONE_ID)" ]; then \
    echo "DOMAIN and HOSTED_ZONE_ID must be provided, e.g. make deploy ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123"; \
    exit 1; \
  fi
  terraform -chdir=$(TF_DIR) apply -auto-approve $(TF_VARS)

destroy:
  @if [ -z "$(DOMAIN)" ] || [ -z "$(HOSTED_ZONE_ID)" ]; then \
    echo "DOMAIN and HOSTED_ZONE_ID must be provided, e.g. make destroy ENV=dev DOMAIN=dev.example.com HOSTED_ZONE_ID=Z123"; \
    exit 1; \
  fi
  terraform -chdir=$(TF_DIR) destroy -auto-approve $(TF_VARS)

fmt:
  terraform fmt -recursive

validate:
  terraform -chdir=$(TF_DIR) validate
