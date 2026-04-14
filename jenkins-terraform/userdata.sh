#!/bin/bash

set -e
exec > /var/log/user-data.log 2>&1

# Update system and install dependencies
apt update -y
apt install -y fontconfig openjdk-21-jre wget curl gnupg

# Create keyrings directory
mkdir -p /etc/apt/keyrings

# Add Jenkins repository key
wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

# Add Jenkins repository
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  > /etc/apt/sources.list.d/jenkins.list

# Prevent Jenkins from auto-starting during install
systemctl disable jenkins || true

# Install Jenkins
apt update -y
apt install -y jenkins

# Ensure Jenkins is stopped
systemctl stop jenkins || true

# Disable setup wizard (clean override)
sed -i '/^JENKINS_JAVA_OPTIONS=/d' /etc/default/jenkins
echo 'JENKINS_JAVA_OPTIONS="-Djenkins.install.runSetupWizard=false"' >> /etc/default/jenkins

# Set Jenkins home
export JENKINS_HOME=/var/lib/jenkins

# Ensure plugin CLI is available
export PATH=$PATH:/usr/bin

# Install plugins BEFORE first start
curl -fL -o /usr/local/bin/jenkins-plugin-manager.jar \
https://github.com/jenkinsci/plugin-installation-manager-tool/releases/download/2.13.0/jenkins-plugin-manager-2.13.0.jar

java -jar /usr/local/bin/jenkins-plugin-manager.jar \
  --war /usr/share/java/jenkins.war \
  --plugin-download-directory /var/lib/jenkins/plugins \
  --plugins git github workflow-aggregator docker-workflow blueocean credentials-binding ssh-agent pipeline-stage-view

# Create init script directory
mkdir -p /var/lib/jenkins/init.groovy.d

# Create admin user via Groovy
cat <<EOF > /var/lib/jenkins/init.groovy.d/basic-security.groovy
#!groovy

import jenkins.model.*
import hudson.security.*
import jenkins.install.*

def instance = Jenkins.instance

def hudsonRealm = new HudsonPrivateSecurityRealm(false)
hudsonRealm.createAccount("admin", "admin123")
instance.setSecurityRealm(hudsonRealm)

def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
strategy.setAllowAnonymousRead(false)
instance.setAuthorizationStrategy(strategy)

instance.setInstallState(InstallState.INITIAL_SETUP_COMPLETED)

instance.save()
EOF

# Set correct permissions
chown -R jenkins:jenkins /var/lib/jenkins


# Mark setup as completed (CRITICAL FIX)
echo "2.0" > /var/lib/jenkins/jenkins.install.UpgradeWizard.state
chown jenkins:jenkins /var/lib/jenkins/jenkins.install.UpgradeWizard.state


# Start Jenkins
systemctl daemon-reexec
systemctl enable jenkins
systemctl start jenkins

# Install Docker
apt install -y docker.io
usermod -aG docker jenkins
systemctl enable docker
systemctl start docker