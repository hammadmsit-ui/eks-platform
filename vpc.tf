resource "aws_vpc" "main" {
  #checkov:skip=CKV2_AWS_11:Flow logs deferred to control lab cost
  # The CIDR block for the VPC
  cidr_block = "192.168.0.0/16"

  # Make your instances shared on the host
  instance_tenancy = "default"

  # Required for EKS. Enable/Disable DNS support in the VPC
  enable_dns_support = true

  # Required for EKS. Enable/Disable DNS hostnames in the VPC
  enable_dns_hostnames = true

  # Requests an Amazon-provided IPv6 CIDR block with a /56 prefix length
  assign_generated_ipv6_cidr_block = false

  # A map of tags to assign to the resource

  tags = {
    "Name" = "main"
  }
}
