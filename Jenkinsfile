pipeline {
    agent any
    environment {
        IMAGE = 'thirulok2001/trend-app'
    }
    stages {
        stage('Build') {
            steps {
                sh 'docker build -t $IMAGE:$BUILD_NUMBER -t $IMAGE:latest .'
            }
        }
        stage('Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DUSER', passwordVariable: 'DPASS')]) {
                    sh 'echo $DPASS | docker login -u $DUSER --password-stdin'
                    sh 'docker push $IMAGE:$BUILD_NUMBER'
                    sh 'docker push $IMAGE:latest'
                }
            }
        }
        stage('Deploy') {
            steps {
                sh 'aws eks update-kubeconfig --name trend-eks --region ap-southeast-2'
                sh 'kubectl apply -f deployment.yaml -f service.yaml'
                sh 'kubectl set image deployment/trend-app trend-app=$IMAGE:$BUILD_NUMBER'
                sh 'kubectl rollout status deployment/trend-app'
            }
        }
    }
}