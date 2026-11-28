#!/bin/bash
export DEBIAN_FRONTEND=noninteractive

# Update system and install core packages
apt-get update
apt-get install -y fontconfig openjdk-21-jre wget gnupg apt-transport-https lsb-release curl

# Jenkins installation (2026 signing key; 2023 key expired on 26 Mar 2026)
wget -O /usr/share/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
  && echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list \
  && apt-get update \
  && apt-get install -y jenkins

# Docker installation
apt-get install -y docker.io

# User group permission (user_data root se chalta hai, isliye $USER ki jagah ubuntu)
usermod -aG docker ubuntu
usermod -aG docker jenkins

systemctl enable --now docker
systemctl enable --now jenkins
systemctl restart jenkins

# Trivy (apt-key deprecated hai, isliye signed-by keyring)
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor -o /usr/share/keyrings/trivy.gpg
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" > /etc/apt/sources.list.d/trivy.list
apt-get update -y
apt-get install -y trivy

# AWS CLI, Helm, kubectl
apt-get install -y snapd
snap install aws-cli --classic
snap install helm --classic
snap install kubectl --classic
