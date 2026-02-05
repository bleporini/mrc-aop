#!/usr/bin/env bash

for i in {0..2};do ssh -t broker-$i "sudo systemctl start confluent-server";done
for i in {0..2};do ssh -t broker-$i "echo broker-$i \$(systemctl status confluent-server|grep Active)";done