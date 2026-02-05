resource "aws_route53_zone" "private" {
  name = "confluent.internal"

  vpc {
    vpc_id = aws_vpc.confluent_vpc.id
  }
}

resource "aws_route53_record" "bastion" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "bastion"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.bastion.private_ip]
}

resource "aws_route53_record" "kraft" {
  count   = var.kraft_instance_count
  zone_id = aws_route53_zone.private.zone_id
  name    = "kraft-${count.index}"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.kraft[count.index].private_ip]
}

resource "aws_route53_record" "broker" {
  count   = var.broker_instance_count
  zone_id = aws_route53_zone.private.zone_id
  name    = "broker-${count.index}"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.broker[count.index].private_ip]
}

resource "aws_route53_record" "c3" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "c3"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.c3.private_ip]
}
