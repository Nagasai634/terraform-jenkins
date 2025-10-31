#!/bin/bash
exec > /var/log/startup-script.log 2>&1
set -e

echo "Updating packages..."
sudo apt update -y

echo "Installing Docker..."
sudo apt install docker.io -y
sudo systemctl start docker
sudo systemctl enable docker

echo "Installing Java..."
sudo apt install openjdk-21-jdk -y

echo "Installing Jenkins..."
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update -y
sudo apt install jenkins -y
sudo systemctl start jenkins
sudo systemctl enable jenkins

echo "Creating Dockerfile for Petclinic app..."
sudo tee /home/terraform/Dockerfile > /dev/null << 'EOF'
FROM openjdk:21-slim
RUN apt update -y && apt install -y maven git
WORKDIR /app
RUN git clone https://github.com/spring-projects/spring-petclinic.git 
WORKDIR /app/spring-petclinic
RUN mvn package -DskipTests
EXPOSE 8080
CMD ["java", "-jar", "/app/spring-petclinic/target/spring-petclinic-3.5.0-SNAPSHOT.jar"]
EOF

echo "Building Docker image..."
sudo docker build -t sai:v1 /home/terraform/

echo "Running Docker container..."
sudo docker run -d -p 8081:8080 --name saicontainer sai:v1

echo "Waiting for Jenkins to initialize..."
sleep 120s

sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo "All setup complete!"
