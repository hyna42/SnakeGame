pipeline {
    agent any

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
                sh 'npm test'
            }
        }

        stage('Build') {
            steps {
                sh 'make -v'
                echo '****** DOCKER BUILD ******'
                sh 'make build'
                sh 'docker images'
            }
        }
        stage('Deploy') {
            steps {
                echo 'Déploiement géré plus tard par Ansible et Kubernetes'
            }
        }
    }
}
