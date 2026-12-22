pipeline {
    agent any

    environment {
        NEXUS_URL = "devops-master:8083"
        IMAGE     = "${NEXUS_URL}/game-app"
        TAG = "${BUILD_NUMBER}"
    }

    options {
        skipDefaultCheckout()   // on fait le checkout nous-mêmes, dans le stage Checkout
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm    // reprend le dépôt, la branche et le credential configurés dans le job
            }
        }
        stage('Test') {
            steps {
                echo '****** LANCER LES TESTS ******'
                sh 'pwd && ls -la'
                sh 'cd ./frontend && npm test'
            }
        }

        stage('Build') {
            steps {
                echo '****** DOCKER BUILD ******'
                sh 'make build'
                sh 'docker images'
            }
        }
        stage('Push') {
            steps {
                echo '****** DOCKER LOGIN & PUSH IMAGE TO NEXUS REGISTRY ******'
                //Bind stored credentials to env vars securely
                 withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASS'
                )]){
                  sh 'echo "$NEXUS_PASS" | docker login "$NEXUS_URL" -u "$NEXUS_USER" --password-stdin'
                  sh 'make push'
                }
            }
            post {
              always { 
                echo '****** DOCKER LOGOUT ******'
                sh 'make logout'
              }
            }
        }

        stage('Deploy') {
            steps {
                echo '****** DEPLOY LAST VERSION WITH K8S ******'
                withCredentials([file(
                  credentialsId: 'kubeconfig',
                  variable: 'KUBECONFIG'
                )]){
                 sh 'make deploy'
                }
            }

            post {
                success {    
                  sh 'docker images'
                  echo '****** DELETE IMAGES WHEN DEPLOY SUCCESS ******'
                  sh 'make rmi || true '
                  sh 'docker images'
                }
            }
        }


    }
}
