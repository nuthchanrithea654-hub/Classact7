pipeline {
    agent any

    environment {
        IMAGE_NAME = "foodexpress-app"
        CONTAINER_NAME = "foodexpress-container"
        TERRAFORM_DIR = "terraform"
        APP_DIR = "app"
        SSH_USER = "ubuntu"
        PRIVATE_KEY = "/var/lib/jenkins/.ssh/terrakey"
    }

    stages {

        stage('Clone Source Code') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/nuthchanrithea654-hub/Classact7.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh """
                    cd ${APP_DIR}
                    docker build -t ${IMAGE_NAME}:latest .
                """
            }
        }

        stage('Terraform Init') {
            steps {
                sh """
                    cd ${TERRAFORM_DIR}
                    terraform init
                """
            }
        }

        stage('Terraform Apply') {
            steps {
                sh """
                    cd ${TERRAFORM_DIR}
                    terraform apply -auto-approve
                """
            }
        }

        stage('Get EC2 Public IP') {
            steps {
                script {
                    env.EC2_PUBLIC_IP = sh(
                        script: "cd ${TERRAFORM_DIR} && terraform output -raw ec2_public_ip",
                        returnStdout: true
                    ).trim()
                    echo "EC2 Public IP: ${env.EC2_PUBLIC_IP}"
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                sh """
                    echo "Connecting to EC2 and installing Docker..."

                    ssh -o StrictHostKeyChecking=no -i ${PRIVATE_KEY} ${SSH_USER}@${EC2_PUBLIC_IP} '
                        sudo apt update -y &&
                        sudo apt install -y docker.io &&
                        sudo systemctl enable docker &&
                        sudo systemctl start docker
                    '

                    echo "Copying app to EC2..."

                    scp -o StrictHostKeyChecking=no -i ${PRIVATE_KEY} -r ${APP_DIR} ${SSH_USER}@${EC2_PUBLIC_IP}:/home/${SSH_USER}/foodexpress

                    echo "Running Docker container..."

                    ssh -o StrictHostKeyChecking=no -i ${PRIVATE_KEY} ${SSH_USER}@${EC2_PUBLIC_IP} '
                        cd /home/${SSH_USER}/foodexpress &&
                        sudo docker stop ${CONTAINER_NAME} || true &&
                        sudo docker rm ${CONTAINER_NAME} || true &&
                        sudo docker build -t ${IMAGE_NAME}:latest . &&
                        sudo docker run -d -p 3000:3000 --name ${CONTAINER_NAME} ${IMAGE_NAME}:latest
                    '
                """
            }
        }

        stage('Test Application') {
            steps {
                sh """
                    echo "Waiting for app to start..."
                    sleep 15
                    curl http://${EC2_PUBLIC_IP}:3000
                """
            }
        }
    }

    post {
        success {
            echo "Deployment successful!"
            echo "App URL: http://${env.EC2_PUBLIC_IP}:3000"
        }

        failure {
            echo "Pipeline failed. Check logs."
        }
    }
}