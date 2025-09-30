#!/bin/bash
sudo apt update -y
sudo apt install docker.io -y
sudo systemctl start docker
sudo systemctl enable docker
sudo apt install openjdk-21-jdk -y
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update -y
sudo apt install jenkins -y
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Create Dockerfile in the correct location with proper permissions
sudo tee /home/terraform/Dockerfile > /dev/null << 'EOF'
FROM openjdk:21-slim
RUN apt update -y 
RUN apt install maven -y && apt install git -y
WORKDIR /app
RUN git clone https://github.com/spring-projects/spring-petclinic.git 
RUN cd /app/spring-petclinic && mvn package -DskipTests
EXPOSE 8080
CMD ["java" ,"-jar", "/app/spring-petclinic/target/spring-petclinic-3.5.0-SNAPSHOT.jar"]
EOF

echo "building the docker image"
sudo docker build -t sai:v1 /home/terraform/
echo "start the container"
sudo docker run -d -p 8081:8080 --name saicontainer sai:v1
echo "docker logs"
sudo docker logs saicontainer

sleep 30s

# sudo cat /var/lib/jenkins/secrets/initialAdminPassword