pipeline {
    agent any

    environment {
        // A REMPLACER par ton identifiant Docker Hub
	DOCKER_USER = 'ton_identifiant_dockerhub'
        IMAGE       = "${DOCKER_USER}/convertisseur-temperature"
        CONTAINER   = "test-convertisseur-${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Installation') {
            steps {
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install --quiet -r requirements.txt
                '''
            }
        }

        stage('Tests unitaires') {
            steps {
                sh '''
                    . venv/bin/activate
                    mkdir -p rapports
                    pytest -v --junitxml=rapports/junit.xml
                '''
            }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'rapports/junit.xml'
                }
            }
        }

        stage('Build image') {
            steps {
                sh 'docker build -t $IMAGE:$BUILD_NUMBER -t $IMAGE:latest .'
            }
        }

        stage('Test de l image') {
            steps {
                sh '''
                    docker run -d --name $CONTAINER $IMAGE:$BUILD_NUMBER
                    for i in $(seq 1 30); do
                        if docker exec $CONTAINER python -c "import urllib.request, sys; sys.exit(0 if urllib.request.urlopen('http://localhost:8501/_stcore/health').status == 200 else 1)"; then
                            echo "Application OK"
                            exit 0
                        fi
                        sleep 2
                    done
                    echo "L application ne repond pas"
                    docker logs $CONTAINER
                    exit 1
                '''
            }
            post {
                always {
                    // supprime le conteneur de test meme en cas d'echec
                    sh 'docker rm -f $CONTAINER || true'
                }
            }
        }

        stage('Push Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'DH_USER',
                                                  passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE:$BUILD_NUMBER
                        docker push $IMAGE:latest
                    '''
                }
            }
        }
    }

    post {
        always {
            // deconnexion systematique, meme en cas d'echec
            sh 'docker logout || true'
        }
    }
}
