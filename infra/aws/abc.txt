ECR_REPO=111327547265.dkr.ecr.us-east-1.amazonaws.com/fastapi-app
REGION=us-east-1
IMAGE_NAME=fastapi-app
TAG=$(shell git rev-parse --short HEAD 2>/dev/null || echo latest)
build:
	docker build -f docker/Dockerfile -t fastapi-app . --no-cache

# tag:
# 	docker tag fastapi-app:latest $(ECR_REPO):latest

tag:
	docker tag $(IMAGE_NAME):$(TAG) $(ECR_REPO):$(TAG)
# push: build tag
# 	aws ecr get-login-password --region $(REGION) | docker login --username AWS --password-stdin $(ECR_REPO)
# 	docker push $(ECR_REPO):latest

push: build tag
	@echo "Logging in to ECR..."
	aws ecr get-login-password --region $(REGION) | docker login --username AWS --password-stdin $(ECR_REPO)
	@echo "Pushing image..."
	docker push $(ECR_REPO):$(TAG)
	@echo "Push complete!"

deploy: push
	@echo "Updating ECS service with new image..."
	ls infra/aws
	

	cd infra/aws
	terraform init

	terraform apply -var="image_tag=$(TAG)" -auto-approve
	@echo "Deployment triggered!"