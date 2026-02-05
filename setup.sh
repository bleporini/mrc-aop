#!/usr/bin/env bash

#terraform init
#terraform apply -auto-approve
#scp -o StrictHostKeyChecking=no -i confluent-key.pem  *sh ec2-user@$(terraform output -raw bastion_public_ip):~/

./ssh_bastion.sh ./init.sh
