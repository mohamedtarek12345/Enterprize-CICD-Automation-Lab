pipeline {
  agent any
  stages {
    stage('Build') {
      steps {
        dir('sample-app') {
          sh 'docker build -t sample-app:latest .'
        }
      }
    }
    stage('Run Smoke Tests') {
      steps {
        dir('sample-app') {
          sh 'docker run -d --name sample-app-test -e PORT=3000 -p 3000:3000 sample-app:latest'
          sh 'sleep 2'
          sh 'curl -fsS http://127.0.0.1:3000/healthz'
        }
      }
      post {
        always {
          sh 'docker rm -f sample-app-test || true'
        }
      }
    }
  }
}
