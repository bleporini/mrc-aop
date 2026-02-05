#!/usr/bin/env bash

scp replicas.json broker-0:~/
scp client.properties broker-0:~/

ssh broker-0 'kafka-topics --bootstrap-server broker-0:9092 --create --topic test --partitions 3 --replica-placement replicas.json --config min.insync.replicas=3'

ssh broker-0 'kafka-producer-perf-test --producer.config client.properties --num-records 100000000 --record-size 1000 --throughput 1000 --topic test'