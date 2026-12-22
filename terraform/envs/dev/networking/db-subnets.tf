resource "aws_subnet" "db_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.20.0/24"
  availability_zone = "ap-southeast-2a"

  tags = {
    Name = "employee-private-db-subnet-1"
    Type = "Private-DB"
  }
}

resource "aws_subnet" "db_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "ap-southeast-2b"

  tags = {
    Name = "employee-private-db-subnet-2"
    Type = "Private-DB"
  }
}
