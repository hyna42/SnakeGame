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
        stage('Build') {
            steps {
                sh 'hostname && uptime'
                sh 'node -v && npm -v'
                sh 'npm ci'
            }
        }
        stage('Test') {
            steps {
                sh 'npm test'
            }
        }
        stage('Deploy') {
            steps {
                echo 'Déploiement géré plus tard par Ansible et Kubernetes'
            }
        }
    }
}
