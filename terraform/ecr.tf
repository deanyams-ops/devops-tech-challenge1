resource "aws_ecr_repository" "frontend" {
  name                 = "devops-frontend"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "devops-frontend"
  }
}

resource "aws_ecr_repository" "backend" {
  name                 = "devops-backend"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "devops-backend"
  }
}
