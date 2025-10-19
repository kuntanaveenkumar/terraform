infra/
├── aws/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── modules/
│   │   ├── vpc/
│   │   ├── ecs/
│   │   ├── ecr/
│   │   └── rds/
│   └── env/
│       ├── dev.tfvars
│       └── prod.tfvars
├── azure/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── modules/
│   │   ├── container_registry/
│   │   ├── container_app/
│   │   └── postgres/
│   └── env/
│       ├── dev.tfvars
│       └── prod.tfvars
├── gcp/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── modules/
│   │   ├── vpc/
│   │   ├── cloud_run/
│   │   └── cloud_sql/
│   └── env/
│       ├── dev.tfvars
│       └── prod.tfvars
└── README.md


   environment = [
        { name = "DB_HOST", value = aws_db_instance.postgres.endpoint }
        { name = "DB_USER", value = var.db_username }
        { name = "DB_PASSWORD", value = var.db_password }
        { name = "DB_NAME", value = "fastapidb" }
        ]


        
docker build -f docker/Dockerfile -t fastapi-app 
docker tag fastapi-app:latest 111327547265.dkr.ecr.us-east-1.amazonaws.com/fastapi-app:latest
docker push 111327547265.dkr.ecr.us-east-1.amazonaws.com/fastapi-app:latest

if docker push fails 
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <aws_account_id>.dkr.ecr.us-east-1.amazonaws.com



if no credentials


aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 111327547265.dkr.ecr.us-east-1.amazonaws.com


az group create \
    --name fastapi-rg \
    --location eastus


az acr create \
    --resource-group fastapi-rg \
    --name fastapiappacr \
    --sku Basic \
    --admin-enabled true


aws ecs update-service \
  --cluster fastapi-app-use1-cluster \
  --service fastapi-app-use1-service \
  --force-new-deployment \
  --region us-east-1


  aws ecs update-service \
  --cluster fastapi-app-use2-cluster \
  --service fastapi-app-use2-service \
  --force-new-deployment \
  --region us-east-2

