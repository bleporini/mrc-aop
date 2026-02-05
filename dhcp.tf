
resource "aws_vpc_dhcp_options" "confluent_dhcp_options" {
  domain_name         = "confluent.internal"
  domain_name_servers = ["AmazonProvidedDNS"]

  tags = {
    Name = "confluent-dhcp-options"
  }
}

resource "aws_vpc_dhcp_options_association" "confluent_dhcp_association" {
  vpc_id          = aws_vpc.confluent_vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.confluent_dhcp_options.id
}
