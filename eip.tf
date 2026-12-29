resource "aws_eip" "nat1" {
  #checkov:skip=CKV2_AWS_19:Attached to the NAT gateway
  #EIP may require IGW to exist prior to association.
  # Use depends_on to set an explicit dependency on the IGW.
  depends_on = [
    aws_internet_gateway.main
  ]
}

