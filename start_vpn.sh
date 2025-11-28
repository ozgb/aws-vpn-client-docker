#!/bin/bash

# Cleanup function
cleanup() {
    echo "Cleaning up VPN DNS settings..."
    sudo resolvectl revert tun0 2>/dev/null || true
    echo "DNS cleanup complete"
}

# Set trap to cleanup on exit
trap cleanup EXIT INT TERM

# Start VPN
cd ~/source/repos/aws-vpn-client-docker
docker compose up --build &
VPN_PID=$!

docker logs vpn

# Wait for tun0 to come up
echo "Waiting for VPN connection..."
for i in {1..30}; do
    if ip addr show tun0 &>/dev/null; then
        echo "VPN connected!"
        break
    fi
    sleep 1
done

# Configure DNS
echo "Configuring DNS for StrongDM..."
sudo resolvectl dns tun0 10.3.0.2
sudo resolvectl domain tun0 '~elb.eu-west-1.amazonaws.com' '~eu-west-1.amazonaws.com' '~amazonaws.com'
echo "DNS configured. VPN is ready!"

# Wait for VPN to exit
wait $VPN_PID

# Cleanup happens automatically via trap
