#!/usr/bin/env bash

ssh -t -i confluent-key.pem  ec2-user@$(terraform output -raw bastion_public_ip) "$@"
