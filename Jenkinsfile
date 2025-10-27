pipeline {
    agent any
    
    environment {
        DOCKER_HUB_REPO = '6403246/blue-green-app'
        DOCKER_CREDENTIALS = 'dockerhub-credentials'
        DEPLOYMENT_VERSION = "${params.DEPLOYMENT_COLOR}"
    }
    
    parameters {
        choice(name: 'DEPLOYMENT_COLOR', choices: ['blue', 'green'], description: 'Choose deployment version')
        booleanParam(name: 'SWITCH_TRAFFIC', defaultValue: false, description: 'Switch traffic after deployment')
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        // stage('Setup Infrastructure') {
        //     steps {
        //         script {
        //             dir('terraform') {
        //                 sh '''
        //                     terraform init
        //                     terraform apply -auto-approve
        //                 '''
        //             }
        //         }
        //     }
        // }
        
        stage('Build and Push Docker Image') {
            steps {
                script {
                    def color = env.DEPLOYMENT_VERSION
                    def bgColor = color == 'blue' ? '#0000FF' : '#00FF00'
                    def versionNum = color == 'blue' ? '1.0' : '2.0'
                    
                    sh """
                        sed 's/VERSION_COLOR/${bgColor}/g; s/VERSION_NAME/${color.toUpperCase()}/g; s/VERSION_NUMBER/${versionNum}/g' app/index.html > app/index-temp.html
                        mv app/index-temp.html app/index.html
                    """
                    
                    docker.withRegistry('https://index.docker.io/v1/', env.DOCKER_CREDENTIALS) {
                        def customImage = docker.build("${env.DOCKER_HUB_REPO}:${color}")
                        customImage.push()
                    }
                }
            }
        }
        
        stage('Deploy to Kubernetes') {
            steps {
                script {
                    sh """
                        sed 's/6403246/${env.DOCKER_HUB_REPO.split('/')[0]}/g' k8s/${env.DEPLOYMENT_VERSION}-deployment.yaml | kubectl apply -f -
                        kubectl rollout status deployment/app-${env.DEPLOYMENT_VERSION}
                    """
                }
            }
        }
        
        stage('Deploy Service') {
            steps {
                script {
                    sh 'kubectl apply -f k8s/service.yaml || true'
                }
            }
        }
        
        stage('Switch Traffic') {
            when {
                expression { params.SWITCH_TRAFFIC == true }
            }
            steps {
                script {
                    sh """
                        kubectl patch service app-service -p '{"spec":{"selector":{"version":"${env.DEPLOYMENT_VERSION}"}}}'
                        echo "Traffic switched to ${env.DEPLOYMENT_VERSION}"
                    """
                }
            }
        }
        
        stage('Verification') {
            steps {
                script {
                    sh '''
                        echo "Current deployments:"
                        kubectl get deployments
                        echo "\\nCurrent service routing:"
                        kubectl get service app-service -o jsonpath='{.spec.selector.version}'
                        echo "\\n\\nAccess application at: http://$(minikube ip):30080"
                    '''
                }
            }
        }
    }
    
    post {
        success {
            echo 'Deployment successful!'
        }
        failure {
            echo 'Deployment failed!'
        }
    }
}