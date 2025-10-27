pipeline {
    agent any
    
    environment {
        DOCKER_HUB_REPO = 'sarohaanamika/blue-green-app'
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
                echo "Code checked out successfully"
            }
        }
        
        stage('Build and Push Docker Image') {
            steps {
                script {
                    def color = env.DEPLOYMENT_VERSION
                    def bgColor = color == 'blue' ? '#0000FF' : '#00FF00'
                    def versionNum = color == 'blue' ? '1.0' : '2.0'
                    
                    echo "Building ${color} version..."
                    
                    // Prepare HTML file
                    sh """
                        sed 's/VERSION_COLOR/${bgColor}/g; s/VERSION_NAME/${color.toUpperCase()}/g; s/VERSION_NUMBER/${versionNum}/g' app/index.html > app/index-temp.html
                        mv app/index-temp.html app/index.html
                        cat app/index.html
                    """
                    
                    // Build Docker image using shell
                    sh """
                        docker build -t ${env.DOCKER_HUB_REPO}:${color} .
                    """
                    
                    // Push using credentials
                    withCredentials([usernamePassword(credentialsId: env.DOCKER_CREDENTIALS, usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                        sh """
                            echo \$DOCKER_PASS | docker login -u \$DOCKER_USER --password-stdin
                            docker push ${env.DOCKER_HUB_REPO}:${color}
                            docker logout
                        """
                    }
                    
                    echo "Docker image pushed: ${env.DOCKER_HUB_REPO}:${color}"
                }
            }
        }
        
        stage('Deploy to Kubernetes') {
            steps {
                script {
                    echo "Deploying ${env.DEPLOYMENT_VERSION} to Kubernetes..."
                    sh """
                        sed 's/YOUR_DOCKERHUB_USERNAME/${env.DOCKER_HUB_REPO.split('/')[0]}/g' k8s/${env.DEPLOYMENT_VERSION}-deployment.yaml | kubectl apply -f -
                        kubectl rollout status deployment/app-${env.DEPLOYMENT_VERSION} --timeout=300s
                    """
                    echo "Deployment app-${env.DEPLOYMENT_VERSION} is ready"
                }
            }
        }
        
        stage('Deploy Service') {
            steps {
                script {
                    echo "Ensuring service is deployed..."
                    sh 'kubectl apply -f k8s/service.yaml'
                    echo "Service deployed successfully"
                }
            }
        }
        
        stage('Switch Traffic') {
            when {
                expression { params.SWITCH_TRAFFIC == true }
            }
            steps {
                script {
                    echo "Switching traffic to ${env.DEPLOYMENT_VERSION}..."
                    sh """
                        kubectl patch service app-service -p '{"spec":{"selector":{"version":"${env.DEPLOYMENT_VERSION}"}}}'
                    """
                    echo "Traffic switched to ${env.DEPLOYMENT_VERSION}"
                }
            }
        }
        
        stage('Verification') {
            steps {
                script {
                    echo "=== Deployment Verification ==="
                    sh '''
                        echo "Current deployments:"
                        kubectl get deployments
                        echo ""
                        echo "Current pods:"
                        kubectl get pods -l app=myapp
                        echo ""
                        echo "Current service routing:"
                        CURRENT_VERSION=$(kubectl get service app-service -o jsonpath='{.spec.selector.version}')
                        echo "Service is routing to: $CURRENT_VERSION"
                        echo ""
                        echo "Service details:"
                        kubectl get service app-service
                    '''
                }
            }
        }
    }
    
    post {
        success {
            echo '✅ Deployment successful!'
            echo 'Access your application using: minikube service app-service --url'
        }
        failure {
            echo '❌ Deployment failed!'
            echo 'Check the logs above for details.'
        }
        always {
            echo 'Pipeline execution completed'
        }
    }
}