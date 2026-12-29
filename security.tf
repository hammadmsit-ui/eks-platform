data "aws_caller_identity" "current" {}

resource "aws_kms_key" "eks" {
  description             = "EKS secrets encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 7
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AccountAdmin"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })
}

resource "aws_cloudwatch_log_group" "eks" {
  #checkov:skip=CKV_AWS_158:Default encryption is enough for a lab
  #checkov:skip=CKV_AWS_338:Short retention for a short-lived lab
  name              = "/aws/eks/eks/cluster"
  retention_in_days = 7
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id
}
