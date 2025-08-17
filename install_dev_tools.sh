#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
apt-get update -y

PACKAGES="docker.io docker-compose python3 python3-pip python3-venv"

for prog in $PACKAGES; do
  if dpkg -l | grep -qw "$prog"; then
    echo "$prog is already installed."
  else
    echo "Installing $prog..."
    apt-get install -y "$prog"
  fi
done

# Install Django via pip if not already installed
if python3 -m pip show django >/dev/null 2>&1; then
  echo "Django is already installed."
else
  echo "Installing Django..."
  python3 -m pip install --user Django
fi

echo "All tools are installed!"