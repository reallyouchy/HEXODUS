#!/usr/bin/env bash
# Online play over localhost: a host with one online seat and a client that plays it.
cd "$(dirname "$0")/.."
(timeout 200 godot --headless --script tests/net_host.gd > build/net_host.log 2>&1 &)
sleep 3
timeout 190 godot --headless --script tests/net_client.gd > build/net_client.log 2>&1
sleep 4
grep -q "HOST OK" build/net_host.log && grep -q "CLIENT OK" build/net_client.log && echo "PASS • online host and client" || { tail -n 20 build/net_host.log build/net_client.log; exit 1; }
