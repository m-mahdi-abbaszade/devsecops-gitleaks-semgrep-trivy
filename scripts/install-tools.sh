#!/usr/bin/env bash
set -e

# Install the demo tools on Ubuntu.

sudo apt update
sudo apt install -y docker.io git curl wget gnupg pipx

# Add the official Trivy apt repository.
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee /etc/apt/sources.list.d/trivy.list
sudo apt update
sudo apt install -y trivy

# Semgrep
pipx install semgrep
pipx ensurepath

# Docker images used by the pipeline
sudo docker pull zricethezav/gitleaks:latest
sudo docker pull python:3.8-slim

echo "All tools are installed."
echo "Now run: source ~/.bashrc"
echo "Then check: trivy --version && semgrep --version && docker --version"
