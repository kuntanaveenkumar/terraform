

# ---------------------------------------------------
# Data Sources for Availability Zones
# ---------------------------------------------------
data "aws_availability_zones" "use1_azs" {
  provider = aws.use1
  state    = "available"
}

data "aws_availability_zones" "use2_azs" {
  provider = aws.use2
  state    = "available"
}

# ---------------------------------------------------
# VPCs
# ---------------------------------------------------
resource "aws_vpc" "use1_vpc" {
  provider   = aws.use1
  cidr_block = "10.0.0.0/16"
  tags       = { Name = "${var.app_name}-use1-vpc" }
}

resource "aws_vpc" "use2_vpc" {
  provider   = aws.use2
  cidr_block = "10.1.0.0/16"
  tags       = { Name = "${var.app_name}-use2-vpc" }
}

# ---------------------------------------------------
# Internet Gateways
# ---------------------------------------------------
resource "aws_internet_gateway" "use1_igw" {
  provider = aws.use1
  vpc_id   = aws_vpc.use1_vpc.id
  tags     = { Name = "${var.app_name}-use1-igw" }
}

resource "aws_internet_gateway" "use2_igw" {
  provider = aws.use2
  vpc_id   = aws_vpc.use2_vpc.id
  tags     = { Name = "${var.app_name}-use2-igw" }
}

# ---------------------------------------------------
# Public Route Tables
# ---------------------------------------------------
resource "aws_route_table" "use1_public_rt" {
  provider = aws.use1
  vpc_id   = aws_vpc.use1_vpc.id
  tags     = { Name = "${var.app_name}-use1-public-rt" }

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.use1_igw.id
  }
}

resource "aws_route_table" "use2_public_rt" {
  provider = aws.use2
  vpc_id   = aws_vpc.use2_vpc.id
  tags     = { Name = "${var.app_name}-use2-public-rt" }

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.use2_igw.id
  }
}

# ---------------------------------------------------
# Public Subnets
# ---------------------------------------------------
resource "aws_subnet" "use1_public" {
  provider                = aws.use1
  count                   = 2
  vpc_id                  = aws_vpc.use1_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.use1_vpc.cidr_block, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.use1_azs.names[count.index]
  tags = {
    Name = "${var.app_name}-use1-public-subnet-${count.index + 1}"
  }
}

resource "aws_subnet" "use2_public" {
  provider                = aws.use2
  count                   = 2
  vpc_id                  = aws_vpc.use2_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.use2_vpc.cidr_block, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.use2_azs.names[count.index]
  tags = {
    Name = "${var.app_name}-use2-public-subnet-${count.index + 1}"
  }
}

# ---------------------------------------------------
# Route Table Associations
# ---------------------------------------------------
resource "aws_route_table_association" "use1_public_assoc" {
  provider       = aws.use1
  count          = length(aws_subnet.use1_public)
  subnet_id      = aws_subnet.use1_public[count.index].id
  route_table_id = aws_route_table.use1_public_rt.id
}

resource "aws_route_table_association" "use2_public_assoc" {
  provider       = aws.use2
  count          = length(aws_subnet.use2_public)
  subnet_id      = aws_subnet.use2_public[count.index].id
  route_table_id = aws_route_table.use2_public_rt.id
}

#
#| Resource Type           | Region               | Count   | Description                                |
#| ----------------------- | -------------------- | ------- | ------------------------------------------ |
#| VPC                     | us-east-1, us-east-2 | 2 total | Creates isolated networks                  |
#| Internet Gateway        | us-east-1, us-east-2 | 2 total | Enables internet access                    |
#| Route Table             | us-east-1, us-east-2 | 2 total | Defines routes for public subnets          |
#| Subnets                 | us-east-1, us-east-2 | 4 total | Creates 2 public subnets per region        |
#| Route Table Association | us-east-1, us-east-2 | 4 total | Associates subnets with their route tables |
