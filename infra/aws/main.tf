provider "aws" {
  alias  = "use1"
  region = var.aws_region1
}

provider "aws" {
  alias  = "use2"
  region = var.aws_region2
}