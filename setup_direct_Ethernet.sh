#!/bin/bash

echo "--- Network Profile Manager ---"

# 1. List all ethernet interfaces and allow user to choose
echo "Available Ethernet Interfaces:"
interfaces=($(nmcli -t -f DEVICE,TYPE device | grep ":ethernet" | cut -d: -f1))

if [ ${#interfaces[@]} -eq 0 ]; then
    echo "No ethernet interfaces found. Exiting."
    exit 1
fi

for i in "${!interfaces[@]}"; do
    echo "$i) ${interfaces[$i]}"
done

read -p "Select the interface index (0-$((${#interfaces[@]} - 1))): " idx
TARGET_IFACE=${interfaces[$idx]}

if [ -z "$TARGET_IFACE" ]; then
    echo "Invalid selection."
    exit 1
fi

# 2. Check if DirectEthernet profile exists
PROFILE_NAME="DirectEthernet"
EXISTS=$(nmcli connection show | grep -w "$PROFILE_NAME")

# 3. Allow user to select IP suffix (1-10)
echo "Enter the last digit for the IP 192.168.10.X"
read -p "Choose a number between 1 and 10: " IP_SUFFIX

if [[ ! "$IP_SUFFIX" =~ ^[1-9]$|^10$ ]]; then
    echo "Invalid IP range. Please choose 1-10."
    exit 1
fi

FULL_IP="192.168.10.$IP_SUFFIX/24"

# Logic to Add or Modify
if [ -n "$EXISTS" ]; then
    echo "Profile '$PROFILE_NAME' exists. Updating configuration..."
    sudo nmcli con mod "$PROFILE_NAME" ifname "$TARGET_IFACE" ip4 "$FULL_IP" ipv4.method manual
else
    echo "Creating new profile '$PROFILE_NAME'..."
    sudo nmcli con add type ethernet con-name "$PROFILE_NAME" ifname "$TARGET_IFACE" ip4 "$FULL_IP" ipv4.method manual
fi

# Bring the connection up
echo "Activating connection..."
sudo nmcli con up "$PROFILE_NAME"
