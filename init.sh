#!/usr/bin/env bash
python3.11 -m pip install --upgrade "ansible-core==2.16.0"
python3.11 -m pip install bcrypt
ansible-galaxy collection install community.general confluent.platform
ansible-playbook -i inventory.yml confluent.platform.all


