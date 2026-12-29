terraform {
  backend "s3" {
    bucket       = "hammad-tfstate-090291138543"
    key          = "eks/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
