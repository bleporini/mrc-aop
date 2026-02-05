#!/usr/bin/env bash

for i in {0..2};do ssh broker-$i "sudo kill -9 \$(systemctl show --property MainPID --value confluent-server)";done
for i in {0..2};do ssh -t broker-$i "echo broker-$i \$(systemctl status confluent-server|grep Active)";done