resource "tls_private_key" "confluent_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "confluent_key_pem" {
  content         = tls_private_key.confluent_key.private_key_pem
  filename        = "confluent-key.pem"
  file_permission = "0400"
}

resource "aws_key_pair" "confluent_key" {
  key_name   = "confluent-key"
  public_key = tls_private_key.confluent_key.public_key_openssh
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.small"
  key_name               = aws_key_pair.confluent_key.key_name
  subnet_id              = aws_subnet.confluent_public_subnet.id
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "bastion-root-disk"
    }
  }

  user_data = <<-EOF
              #!/bin/bash
              sudo dnf install python3.11 python3.11-pip  vim nc -y
              EOF

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = tls_private_key.confluent_key.private_key_pem
    host        = self.public_ip
  }

  provisioner "file" {
    source      = "confluent-key.pem"
    destination = "/home/ec2-user/.ssh/id_rsa"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod 400 /home/ec2-user/.ssh/id_rsa"
    ]
  }

  provisioner "file" {
    source      = "${path.module}/inventory.yml"
    destination = "/home/ec2-user/inventory.yml"
  }

  provisioner "file" {
    source      = "${path.module}/ansible.cfg"
    destination = "/home/ec2-user/ansible.cfg"
  }
  provisioner "file" {
    source      = "${path.module}/client.properties"
    destination = "/home/ec2-user/client.properties"
  }
  provisioner "file" {
    source      = "${path.module}/replicas.json"
    destination = "/home/ec2-user/replicas.json"
  }

  tags = {
    Name = "bastion-host"
  }
}

resource "aws_instance" "kraft" {
  count                  = var.kraft_instance_count
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.confluent_key.key_name
  subnet_id              = aws_subnet.confluent_private_subnet.id
  vpc_security_group_ids = [aws_security_group.confluent_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo dnf install python3.11 python3.11-pip  vim nc -y
              python3.11 -m pip install pyyml
              EOF

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "kraft-${count.index}-root-disk"
    }
  }

  tags = {
    Name = "kraft-${count.index}"
  }
}

resource "aws_instance" "broker" {
  count                  = var.broker_instance_count
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.confluent_key.key_name
  subnet_id              = aws_subnet.confluent_private_subnet.id
  vpc_security_group_ids = [aws_security_group.confluent_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo dnf install python3.11 python3.11-pip nc vim -y
              python3.11 -m pip install pyyml
              EOF

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "broker-${count.index}-root-disk"
    }
  }

  tags = {
    Name = "broker-${count.index}"
  }
}

resource "aws_instance" "c3" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.confluent_key.key_name
  subnet_id              = aws_subnet.confluent_private_subnet.id
  vpc_security_group_ids = [aws_security_group.confluent_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo dnf install python3.11 python3.11-pip vim nc -y
              python3.11 -m pip install pyyml bcrypt
              EOF

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true

    tags = {
      Name = "c3-root-disk"
    }
  }

  tags = {
    Name = "confluent-control-center"
  }
}
