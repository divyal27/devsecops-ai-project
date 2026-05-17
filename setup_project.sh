#!/bin/bash

# Create main project directories
mkdir -p ci-cd/jenkins ci-cd/sonarqube ci-cd/trivy ci-cd/opa
mkdir -p microservices/frontend-web microservices/auth-service microservices/product-service microservices/cart-service microservices/checkout-service microservices/payment-service microservices/shipping-service microservices/recommendation-engine microservices/ai-shopping-assistant
mkdir -p kubernetes/base kubernetes/applications kubernetes/helm-charts/microservices-chart/templates kubernetes/helm-charts/argocd-chart/templates
mkdir -p monitoring/prometheus monitoring/grafana
mkdir -p scripts

# Create README.md
cat <<EOF > README.md
# End-to-End DevSecOps + AI Project

This repository contains the foundational structure for an End-to-End DevSecOps + AI project, as outlined in the provided architecture diagram. The project aims to demonstrate a comprehensive CI/CD pipeline, security integrations, Kubernetes deployment with GitOps, and monitoring capabilities for a microservices-based application with AI components.

## Architecture Overview

The project architecture is designed around several key components:

*   **CI/CD Pipeline**: Jenkins for continuous integration and delivery, Docker Hub for containerization, Git Repository for source code management, SonarQube for code quality, Trivy for vulnerability scanning, and OPA for policy enforcement.
*   **Microservices**: A sample set of microservices including Frontend Web, Auth Service, Product Service, Cart Service, Checkout Service, Payment Service, Shipping Service, Recommendation Engine, and AI Shopping Assistant.
*   **Kubernetes Cluster**: AWS EKS (or GKE for this implementation) as the container orchestration platform.
*   **Data Stores**: PostgreSQL and Redis Cache for data persistence and caching.
*   **Secrets Management**: AWS Secrets Manager (or GCP Secret Manager) for secure storage of sensitive information.
*   **GitOps Deployment**: ArgoCD for continuous deployment using Git as the single source of truth, and Helm for packaging Kubernetes applications.
*   **Monitoring**: Prometheus for metrics collection and Grafana for dashboarding and visualization.
*   **AI Integration**: LangChain for AI orchestration.

## Project Structure

The repository is organized into the following main directories:

*   `ci-cd/`: Contains configurations and scripts related to the CI/CD pipeline.
*   `microservices/`: Holds the code and Dockerfiles for individual microservices.
*   `kubernetes/`: Includes Kubernetes manifests, Helm charts, and ArgoCD application definitions.
*   `monitoring/`: Stores configurations for Prometheus and Grafana.
*   `scripts/`: Utility scripts for setting up infrastructure and tools.

## Getting Started

Refer to the `project_guide.md` for a simplified, step-by-step guide on how to set up and deploy this project on Google Cloud Platform (GCP).
EOF

# Create gcp_feasibility_report.md
cat <<EOF > gcp_feasibility_report.md
# GCP Free Tier Feasibility Report for DevSecOps + AI Project

## Project Overview
The project involves a complex microservices architecture with multiple DevSecOps tools:
- **CI/CD**: Jenkins
- **Security**: SonarQube, Trivy, OPA
- **Orchestration**: Kubernetes (GKE instead of EKS)
- **GitOps**: ArgoCD
- **Monitoring**: Prometheus, Grafana
- **AI**: LangChain, AI Shopping Assistant, Recommendation Engine
- **Databases**: PostgreSQL, Redis

## GCP Free Tier Analysis

### 1. The $300 Free Trial Credit
- **Feasibility**: **High**.
- **Details**: New GCP accounts receive $300 in credits valid for 90 days. This is more than enough to run the entire stack for a few weeks of learning and experimentation.
- **Resource Costs**:
    - **GKE (Kubernetes)**: A small cluster (e.g., 3 nodes of `e2-medium`) costs roughly $75-$100/month.
    - **Jenkins/SonarQube**: Running these on a separate VM (e.g., `e2-standard-2`) costs about $50/month.
    - **Total**: The $300 credit can easily cover 2-3 months of continuous usage or much longer if resources are stopped when not in use.

### 2. GCP \"Always Free\" Tier
- **Feasibility**: **Low** for the full stack.
- **Details**: The \"Always Free\" tier is very limited (e.g., 1 `e2-micro` instance, 30GB disk).
- **Constraints**:
    - **Jenkins**: Requires at least 4GB RAM (`e2-medium`) to run smoothly with plugins.
    - **SonarQube**: Requires at least 4GB RAM and significant CPU for analysis.
    - **GKE**: The free tier only covers the cluster management fee ($74.40/month), but you still pay for the worker nodes (VMs).
    - **Microservices**: Running 8+ microservices plus monitoring (Prometheus/Grafana) will exceed the `e2-micro` limits immediately.

## Conclusion
- **Can you complete it with a free GCP account?** **YES**, provided you use the **$300 Free Trial credit**.
- **Can you run it forever for free?** **NO**. The resource requirements for SonarQube, Jenkins, and a multi-service Kubernetes cluster far exceed the \"Always Free\" limits.

## Recommendations for Cost Savings
1. **Use Preemptible/Spot VMs**: Reduce GKE node costs by 60-80%.
2. **Stop Resources**: Shut down the GKE cluster and Jenkins VM when not actively working.
3. **Consolidate**: Run Jenkins and SonarQube on the same VM if possible, or even inside the GKE cluster to save on management overhead.
4. **Cleanup**: Delete the project once finished to avoid unexpected charges after the credit expires.
EOF

# Create project_guide.md
cat <<EOF > project_guide.md
# End-to-End DevSecOps + AI Project: Simplified Guide

This guide provides a simplified, step-by-step approach to implementing the DevSecOps + AI project. It assumes basic familiarity with cloud concepts and command-line interfaces.

## 1. Prerequisites

Before you begin, ensure you have the following:

*   **Google Cloud Platform (GCP) Account**: A free trial account with $300 credit is recommended for initial setup and experimentation. Refer to `gcp_feasibility_report.md` for details on free tier limitations.
*   **`gcloud` CLI**: Google Cloud SDK installed and configured.
*   **`kubectl` CLI**: Kubernetes command-line tool installed.
*   **`helm` CLI**: Helm package manager installed.
*   **`docker` CLI**: Docker installed on your local machine.
*   **Git**: Version control system installed.
*   **GitHub Account**: For hosting your code repository.

## 2. GCP Project and GKE Cluster Setup

This project will use Google Kubernetes Engine (GKE) to host the microservices. You will need to set up a GCP project and provision a GKE cluster.

1.  **Create a GCP Project**: Go to the [GCP Console](https://console.cloud.google.com/ ) and create a new project. Note down your Project ID.
2.  **Enable APIs**: Ensure the Kubernetes Engine API, Compute Engine API, and Cloud Build API are enabled for your project.
3.  **Provision GKE Cluster**: Use the `scripts/setup-gke.sh` script (located in your project directory) to create a GKE cluster. **Remember to replace `your-gcp-project-id` with your actual Project ID.**

    ```bash
    chmod +x scripts/setup-gke.sh
    ./scripts/setup-gke.sh
    ```

    This script will create a GKE cluster with 3 `e2-medium` nodes, which is a good starting point for this project.

## 3. CI/CD Pipeline Setup (Jenkins, SonarQube, Trivy, OPA)

This section outlines the setup for your Continuous Integration/Continuous Deployment (CI/CD) pipeline using Jenkins and various security tools.

1.  **Install Jenkins**: Jenkins will orchestrate your pipeline. You can install Jenkins on a dedicated Virtual Machine (VM) in GCP or deploy it within your GKE cluster. For simplicity, we\\'ll assume a VM installation for now. The `scripts/install-jenkins.sh` is a placeholder; you\\'ll need to follow official Jenkins documentation for a complete installation.

    *   **High-Level Steps for Jenkins VM Installation**:
        1.  Create a Compute Engine VM instance (e.g., `e2-standard-2` with Ubuntu).
        2.  SSH into the VM.
        3.  Install Java Development Kit (JDK).
        4.  Install Jenkins using its package repository.
        5.  Access Jenkins via its public IP and complete the setup wizard.
        6.  Install necessary plugins (e.g., Git, Docker, Kubernetes, SonarQube Scanner).

2.  **Integrate SonarQube**: SonarQube performs static code analysis. You can run SonarQube on a separate VM or as a Docker container. Configure Jenkins to use the `ci-cd/sonarqube/sonar-project.properties` file for analysis.

3.  **Integrate Trivy**: Trivy is used for vulnerability scanning of container images. Integrate Trivy into your Jenkins pipeline to scan Docker images before deployment.

4.  **Integrate OPA (Open Policy Agent)**: OPA enforces policies as code. Use the `ci-cd/opa/policy.rego` file to define security policies for your Kubernetes manifests and Dockerfiles.

## 4. Microservices Development and Containerization

The project includes several microservices. For this guide, we\\'ll focus on containerizing them.

1.  **Develop Microservices**: The `microservices/` directory contains placeholders for each service. You would typically develop the application logic for each service (e.g., `app.py` and `requirements.txt` for Python services).
2.  **Containerize Microservices**: Each microservice directory contains a `Dockerfile` (copied from `Dockerfile.template`). This Dockerfile defines how to build a Docker image for the service. You will build and push these images to Docker Hub.

    ```bash
    # Example for frontend-web
    docker build -t your-docker-hub-username/frontend-web:latest microservices/frontend-web
    docker push your-docker-hub-username/frontend-web:latest
    ```

    **Note**: Replace `your-docker-hub-username` with your actual Docker Hub username.

## 5. GitOps with ArgoCD and Helm

ArgoCD will handle the continuous deployment of your microservices to GKE using GitOps principles. Helm charts define your Kubernetes applications.

1.  **Install ArgoCD**: The `scripts/install-argocd.sh` is a placeholder. You will install ArgoCD into your GKE cluster.

    *   **High-Level Steps for ArgoCD Installation**:
        1.  Create a namespace for ArgoCD: `kubectl create namespace argocd`
        2.  Install ArgoCD using its official manifests or Helm chart.
        3.  Access the ArgoCD UI and retrieve the initial admin password.

2.  **Configure Helm Charts**: The `kubernetes/helm-charts/` directory contains Helm charts for your microservices and ArgoCD. Customize `values.yaml` files as needed.

3.  **Deploy with ArgoCD**: Create ArgoCD `Application` resources (e.g., `kubernetes/applications/microservices-app.yaml`) that point to your Git repository and Helm charts. ArgoCD will then automatically deploy and synchronize your applications to the GKE cluster.

    *   **High-Level Steps for ArgoCD Application Setup**:
        1.  Fork this project repository to your GitHub account.
        2.  Update `kubernetes/applications/microservices-app.yaml` with your forked repository URL.
        3.  Apply the ArgoCD application manifest: `kubectl apply -f kubernetes/applications/microservices-app.yaml`

## 6. Monitoring with Prometheus and Grafana

Prometheus and Grafana will provide monitoring and observability for your cluster and applications.

1.  **Install Prometheus**: Deploy Prometheus to your GKE cluster. You can use the official Prometheus Helm chart. The `monitoring/prometheus/prometheus.yaml` is a basic configuration.

2.  **Install Grafana**: Deploy Grafana to your GKE cluster. You can use the official Grafana Helm chart. The `monitoring/grafana/grafana-dashboard.json` is a placeholder for a sample dashboard.

3.  **Configure Dashboards**: Access the Grafana UI and import the provided dashboard or create custom dashboards to visualize metrics from Prometheus.

## 7. AI Integration (Recommendation Engine & AI Shopping Assistant)

The AI components are implemented as microservices. Their integration involves:

1.  **Develop AI Logic**: Implement the core AI logic (e.g., recommendation algorithms, natural language processing for the shopping assistant) within these microservices.
2.  **API Integration**: If using external AI services (e.g., OpenAI, Google Gemini), configure API keys and integrate their SDKs into your microservices.
3.  **LangChain**: If using LangChain, integrate it to orchestrate complex AI workflows and interact with various language models.

## Next Steps

This guide provides a high-level overview. Each step involves detailed configuration and implementation. Refer to the official documentation of each tool for in-depth instructions. Good luck with your DevSecOps + AI project!
EOF

# Create ci-cd/jenkins/Jenkinsfile
cat <<EOF > ci-cd/jenkins/Jenkinsfile
pipeline {
    agent any

    environment {
        DOCKER_HUB_CREDENTIALS = credentials(\'dockerhub-creds\') // Jenkins credential ID for Docker Hub
        SONAR_HOST_URL = \'http://sonarqube-service:9000\' // Replace with your SonarQube URL
        SONAR_TOKEN = credentials(\'sonarqube-token\' ) // Jenkins credential ID for SonarQube token
    }

    stages {
        stage(\'Checkout\') {
            steps {
                git branch: \'main\', url: \'https://github.com/your-repo/devsecops-ai-project.git\' // Replace with your Git repository URL
            }
        }
        stage(\'Build Microservices\' ) {
            steps {
                script {
                    // Build all microservices
                    def services = [\'frontend-web\', \'auth-service\', \'product-service\', \'cart-service\', \'checkout-service\', \'payment-service\', \'shipping-service\', \'recommendation-engine\', \'ai-shopping-assistant\']
                    for (int i = 0; i < services.size(); i++) {
                        def service = services[i]
                        dir(\"microservices/${service}\") {
                            sh \"docker build -t ${env.DOCKER_HUB_USERNAME}/${service}:${env.BUILD_ID} .\"
                            withCredentials([usernamePassword(credentialsId: \'dockerhub-creds\', passwordVariable: \'DOCKER_PASSWORD\', usernameVariable: \'DOCKER_USERNAME\')]) {
                                sh \"echo \\\"$DOCKER_PASSWORD\\\" | docker login -u \\\"$DOCKER_USERNAME\\\" --password-stdin\"
                                sh \"docker push ${env.DOCKER_HUB_USERNAME}/${service}:${env.BUILD_ID}\"
                            }
                        }
                    }
                }
            }
        }
        stage(\'SonarQube Analysis\') {
            steps {
                script {
                    def services = [\'frontend-web\', \'auth-service\', \'product-service\', \'cart-service\', \'checkout-service\', \'payment-service\', \'shipping-service\', \'recommendation-engine\', \'ai-shopping-assistant\']
                    for (int i = 0; i < services.size(); i++) {
                        def service = services[i]
                        dir(\"microservices/${service}\") {
                            withSonarQubeEnv(credentialsId: \'sonarqube-token\', installationName: \'SonarQube\') {
                                sh \"/opt/sonar-scanner/bin/sonar-scanner -Dsonar.projectKey=${service} -Dsonar.sources=. -Dsonar.host.url=${SONAR_HOST_URL} -Dsonar.login=${SONAR_TOKEN}\"
                            }
                        }
                    }
                }
            }
        }
        stage(\'Trivy Scan\') {
            steps {
                script {
                    def services = [\'frontend-web\', \'auth-service\', \'product-service\', \'cart-service\', \'checkout-service\', \'payment-service\', \'shipping-service\', \'recommendation-engine\', \'ai-shopping-assistant\']
                    for (int i = 0; i < services.size(); i++) {
                        def service = services[i]
                        sh \"trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 ${env.DOCKER_HUB_USERNAME}/${service}:${env.BUILD_ID}\"
                    }
                }
            }
        }
        stage(\'OPA Policy Enforcement\') {
            steps {
                sh \'opa test ci-cd/opa/policy.rego\'
                sh \'conftest test kubernetes/helm-charts/microservices-chart/templates/deployment.yaml --policy ci-cd/opa/policy.rego\'
            }
        }
        stage(\'Deploy to GKE with ArgoCD\') {
            steps {
                echo \'Deployment will be handled by ArgoCD. Ensure ArgoCD is configured to sync from your Git repository.\'
                // Trigger ArgoCD sync if needed, or rely on its auto-sync capabilities
                // sh \'argocd app sync microservices --grpc-web\'
            }
        }
        stage(\'Monitor with Prometheus & Grafana\') {
            steps {
                echo \'Monitoring dashboards are available in Grafana.\'
            }
        }
    }
}
EOF

# Create ci-cd/sonarqube/sonar-project.properties
cat <<EOF > ci-cd/sonarqube/sonar-project.properties
sonar.projectKey=devsecops-ai-project
sonar.projectName=DevSecOps AI Project
sonar.projectVersion=1.0
sonar.sources=.
sonar.java.binaries=.
EOF

# Create ci-cd/trivy/.trivyignore
cat <<EOF > ci-cd/trivy/.trivyignore
# Add paths to ignore for Trivy scans
# For example:
# **/testdata/*
# **/vendor/*
EOF

# Create ci-cd/opa/policy.rego
cat <<EOF > ci-cd/opa/policy.rego
package kubernetes.admission

deny[msg] {
    input.request.kind.kind == \"Pod\"
    not input.request.object.spec.securityContext.runAsNonRoot
    msg := \"Pods must not run as root\"
}
EOF

# Create microservices files
SERVICES=("frontend-web" "auth-service" "product-service" "cart-service" "checkout-service" "payment-service" "shipping-service" "recommendation-engine" "ai-shopping-assistant")

for service in "${SERVICES[@]}"; do
  cat <<EOF > microservices/${service}/Dockerfile
FROM python:3.9-slim-buster

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD [\"python\", \"app.py\"]
EOF

  cat <<EOF > microservices/${service}/requirements.txt
flask
requests
EOF

  cat <<EOF > microservices/${service}/app.py
from flask import Flask, jsonify

app = Flask(__name__)

@app.route(\"/\")
def hello_world():
    return jsonify(message=\"Hello from a microservice!\")

if __name__ == \"__main__\":
    app.run(host=\"0.0.0.0\", port=8000)
EOF
done

# Create kubernetes/base/kustomization.yaml
cat <<EOF > kubernetes/base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - namespace.yaml
  - secrets.yaml

commonLabels:
  app.kubernetes.io/part-of: devsecops-ai-project
EOF

# Create kubernetes/base/namespace.yaml
cat <<EOF > kubernetes/base/namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: devsecops-ai-project
EOF

# Create kubernetes/base/secrets.yaml
cat <<EOF > kubernetes/base/secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
  namespace: devsecops-ai-project
type: Opaque
data:
  # Example secret, replace with actual base64 encoded values
  # username: YWRtaW4=
  # password: c2VjcmV0cGFzc3dvcmQ=
EOF

# Create kubernetes/helm-charts/microservices-chart/Chart.yaml
cat <<EOF > kubernetes/helm-charts/microservices-chart/Chart.yaml
apiVersion: v2
name: microservices-chart
description: A Helm chart for Kubernetes microservices
version: 0.1.0
appVersion: \"1.0.0\"
EOF

# Create kubernetes/helm-charts/microservices-chart/values.yaml
cat <<EOF > kubernetes/helm-charts/microservices-chart/values.yaml
replicaCount: 1

image:
  repository: your-docker-hub-username/microservice-name
  pullPolicy: IfNotPresent
  # Overrides the image tag whose default is the chart appVersion.
  tag: \"1.0.0\"

imagePullSecrets: []
nameOverride: \"\"
fullnameOverride: \"\"

serviceAccount:
  # Specifies whether a service account should be created
  create: true
  # Annotations to add to the service account
  annotations: {}
  # The name of the service account to use. If not set and create is true, a name is generated using the fullname template
  name: \"\"

podAnnotations: {}
podSecurityContext: {}
  # fsGroup: 2000

securityContext: {}
  # capabilities:
  #   drop:
  #   - ALL
  # readOnlyRootFilesystem: true
  # runAsNonRoot: true
  # runAsUser: 1000

service:
  type: ClusterIP
  port: 80

ingress:
  enabled: false
  className: \"\"
  annotations: {}
    # kubernetes.io/ingress.class: nginx
    # kubernetes.io/tls-acme: \"true\"
  hosts:
    - host: chart-example.local
      paths:
        - path: /
          pathType: ImplementationSpecific
  tls: []
  #  - secretName: chart-example-tls
  #    hosts:
  #      - chart-example.local

resources: {}
  # We usually recommend not to specify default resources and to leave this as a conscious
  # choice for the user. This also increases chances charts run on environments with little
  # resources, such as Minikube.
  # limits:
  #   cpu: 100m
  #   memory: 128Mi
  # requests:
  #   cpu: 100m
  #   memory: 128Mi

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 100
  targetCPUUtilizationPercentage: 80
  # targetMemoryUtilizationPercentage: 80

nodeSelector: {}

tolerations: []

affinity: {}
EOF

# Create kubernetes/helm-charts/microservices-chart/templates/_helpers.tpl
cat <<EOF > kubernetes/helm-charts/microservices-chart/templates/_helpers.tpl
{{/*
Expand the name of the chart.
*/}}
{{- define \"microservices-chart.name\" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define \"microservices-chart.fullname\" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix \"-\" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix \"-\" -}}
{{- else -}}
{{- printf \"%s-%s\" .Release.Name $name | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define \"microservices-chart.chart\" -}}
{{- printf \"%s-%s\" .Chart.Name .Chart.Version | replace \"+\" \"_\" | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define \"microservices-chart.labels\" -}}
helm.sh/chart: {{ include \"microservices-chart.chart\" . }}
{{ include \"microservices-chart.selectorLabels\" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define \"microservices-chart.selectorLabels\" -}}
app.kubernetes.io/name: {{ include \"microservices-chart.name\" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define \"microservices-chart.serviceAccountName\" -}}
{{- if .Values.serviceAccount.create -}}
    {{- default (include \"microservices-chart.fullname\" .) .Values.serviceAccount.name -}}
{{- else -}}
    {{- default \"default\" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}
EOF

# Create kubernetes/helm-charts/microservices-chart/templates/deployment.yaml
cat <<EOF > kubernetes/helm-charts/microservices-chart/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include \"microservices-chart.fullname\" . }}
  labels:
    {{- include \"microservices-chart.labels\" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include \"microservices-chart.selectorLabels\" . | nindent 6 }}
  template:
    metadata:
      {{- with .Values.podAnnotations }}
      annotations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      labels:
        {{- include \"microservices-chart.selectorLabels\" . | nindent 8 }}
    spec:
      {{- with .Values.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      serviceAccountName: {{ include \"microservices-chart.serviceAccountName\" . }}
      securityContext:
        {{- toYaml .Values.podSecurityContext | nindent 8 }}
      containers:
        - name: {{ .Chart.Name }}
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          image: \"{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}\"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
              protocol: TCP
          livenessProbe:
            httpGet:
              path: /
              port: http
          readinessProbe:
            httpGet:
              path: /
              port: http
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
EOF

# Create kubernetes/helm-charts/microservices-chart/templates/service.yaml
cat <<EOF > kubernetes/helm-charts/microservices-chart/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include \"microservices-chart.fullname\" . }}
  labels:
    {{- include \"microservices-chart.labels\" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include \"microservices-chart.selectorLabels\" . | nindent 4 }}
EOF

# Create kubernetes/helm-charts/argocd-chart/Chart.yaml
cat <<EOF > kubernetes/helm-charts/argocd-chart/Chart.yaml
apiVersion: v2
name: argocd-chart
description: A Helm chart for ArgoCD installation
version: 0.1.0
appVersion: \"2.4.0\"
EOF

# Create kubernetes/helm-charts/argocd-chart/values.yaml
cat <<EOF > kubernetes/helm-charts/argocd-chart/values.yaml
# Default values for argocd-chart.
# This is a YAML-formatted file.
# Declare variables to be passed into your templates.

replicaCount: 1

image:
  repository: argoproj/argocd
  pullPolicy: IfNotPresent
  # Overrides the image tag whose default is the chart appVersion.
  tag: \"2.4.0\"

imagePullSecrets: []
nameOverride: \"\"
fullnameOverride: \"\"

serviceAccount:
  # Specifies whether a service account should be created
  create: true
  # Annotations to add to the service account
  annotations: {}
  # The name of the service account to use. If not set and create is true, a name is generated using the fullname template
  name: \"\"

podAnnotations: {}
podSecurityContext: {}
  # fsGroup: 2000

securityContext: {}
  # capabilities:
  #   drop:
  #   - ALL
  # readOnlyRootFilesystem: true
  # runAsNonRoot: true
  # runAsUser: 1000

service:
  type: ClusterIP
  port: 80

ingress:
  enabled: false
  className: \"\"
  annotations: {}
    # kubernetes.io/ingress.class: nginx
    # kubernetes.io/tls-acme: \"true\"
  hosts:
    - host: argocd.example.local
      paths:
        - path: /
          pathType: ImplementationSpecific
  tls: []
  #  - secretName: argocd-example-tls
  #    hosts:
  #      - argocd.example.local

resources: {}
  # We usually recommend not to specify default resources and to leave this as a conscious
  # choice for the user. This also increases chances charts run on environments with little
  # resources, such as Minikube.
  # limits:
  #   cpu: 100m
  #   memory: 128Mi
  # requests:
  #   cpu: 100m
  #   memory: 128Mi

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 100
  targetCPUUtilizationPercentage: 80
  # targetMemoryUtilizationPercentage: 80

nodeSelector: {}

tolerations: []

affinity: {}
EOF

# Create kubernetes/helm-charts/argocd-chart/templates/_helpers.tpl
cat <<EOF > kubernetes/helm-charts/argocd-chart/templates/_helpers.tpl
{{/*
Expand the name of the chart.
*/}}
{{- define \"argocd-chart.name\" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec ).
If release name contains chart name it will be used as a full name.
*/}}
{{- define \"argocd-chart.fullname\" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix \"-\" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix \"-\" -}}
{{- else -}}
{{- printf \"%s-%s\" .Release.Name $name | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define \"argocd-chart.chart\" -}}
{{- printf \"%s-%s\" .Chart.Name .Chart.Version | replace \"+\" \"_\" | trunc 63 | trimSuffix \"-\" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define \"argocd-chart.labels\" -}}
helm.sh/chart: {{ include \"argocd-chart.chart\" . }}
{{ include \"argocd-chart.selectorLabels\" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define \"argocd-chart.selectorLabels\" -}}
app.kubernetes.io/name: {{ include \"argocd-chart.name\" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define \"argocd-chart.serviceAccountName\" -}}
{{- if .Values.serviceAccount.create -}}
    {{- default (include \"argocd-chart.fullname\" .) .Values.serviceAccount.name -}}
{{- else -}}
    {{- default \"default\" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}
EOF

# Create kubernetes/helm-charts/argocd-chart/templates/deployment.yaml
cat <<EOF > kubernetes/helm-charts/argocd-chart/templates/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include \"argocd-chart.fullname\" . }}
  labels:
    {{- include \"argocd-chart.labels\" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include \"argocd-chart.selectorLabels\" . | nindent 6 }}
  template:
    metadata:
      {{- with .Values.podAnnotations }}
      annotations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      labels:
        {{- include \"argocd-chart.selectorLabels\" . | nindent 8 }}
    spec:
      {{- with .Values.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      serviceAccountName: {{ include \"argocd-chart.serviceAccountName\" . }}
      securityContext:
        {{- toYaml .Values.podSecurityContext | nindent 8 }}
      containers:
        - name: {{ .Chart.Name }}
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          image: \"{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}\"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
              protocol: TCP
          livenessProbe:
            httpGet:
              path: /
              port: http
          readinessProbe:
            httpGet:
              path: /
              port: http
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
EOF

# Create kubernetes/helm-charts/argocd-chart/templates/service.yaml
cat <<EOF > kubernetes/helm-charts/argocd-chart/templates/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include \"argocd-chart.fullname\" . }}
  labels:
    {{- include \"argocd-chart.labels\" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include \"argocd-chart.selectorLabels\" . | nindent 4 }}
EOF

# Create kubernetes/applications/microservices-app.yaml
cat <<EOF > kubernetes/applications/microservices-app.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: microservices
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/your-repo/devsecops-ai-project.git # Replace with your Git repository URL
    targetRevision: HEAD
    path: kubernetes/helm-charts/microservices-chart
  destination:
    server: https://kubernetes.default.svc
    namespace: devsecops-ai-project
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
EOF

# Create monitoring/prometheus/prometheus.yaml
cat <<EOF > monitoring/prometheus/prometheus.yaml
apiVersion: monitoring.coreos.com/v1
kind: Prometheus
metadata:
  name: prometheus
  namespace: monitoring
spec:
  replicas: 1
  serviceAccountName: prometheus
  serviceMonitorSelector:
    matchLabels:
      release: prometheus
  resources:
    requests:
      memory: 400Mi
  enableAdminAPI: false
EOF

# Create monitoring/grafana/grafana-dashboard.json
cat <<EOF > monitoring/grafana/grafana-dashboard.json
{
  \"apiVersion\": 1,
  \"annotations\": {
    \"list\": [
      {
        \"builtIn\": 1,
        \"datasource\": \"-- Grafana --\",
        \"enable\": true,
        \"hide\": true,
        \"iconColor\": \"rgba(0, 211, 255, 1 )\",
        \"name\": \"Annotations & Alerts\",
        \"type\": \"dashboard\"
      }
    ]
  },
  \"editable\": true,
  \"gnetId\": null,
  \"graphTooltip\": 1,
  \"id\": null,
  \"links\": [],
  \"panels\": [
    {
      \"datasource\": null,
      \"fieldConfig\": {
        \"defaults\": {
          \"custom\": {},
          \"mappings\": [],
          \"thresholds\": {
            \"mode\": \"absolute\",
            \"steps\": [
              {
                \"color\": \"green\",
                \"value\": null
              },
              {
                \"color\": \"red\",
                \"value\": 80
              }
            ]
          }
        },
        \"overrides\": []
      },
      \"gridPos\": {
        \"h\": 9,
        \"w\": 12,
        \"x\": 0,
        \"y\": 0
      },
      \"id\": 2,
      \"options\": {
        \"colorMode\": \"value\",
        \"graphMode\": \"area\",
        \"justifyMode\": \"auto\",
        \"orientation\": \"auto\",
        \"reduceOptions\": {
          \"calcs\": [
            \"lastNotNull\"
          ],
          \"fields\": \"\",
          \"values\": false
        },
        \"textMode\": \"auto\"
      },
      \"pluginVizId\": \"stat\",
      \"targets\": [
        {
          \"expr\": \"up{job=\\\"prometheus\\\"}\",
          \"refId\": \"A\"
        }
      ],
      \"title\": \"Prometheus Up Status\",
      \"type\": \"stat\"
    }
  ],
  \"schemaVersion\": 27,
  \"style\": \"dark\",
  \"tags\": [],
  \"templating\": {
    \"list\": []
  },
  \"time\": {
    \"from\": \"now-6h\",
    \"to\": \"now\"
  },
  \"timepicker\": {},
  \"timezone\": \"browser\",
  \"title\": \"DevSecOps AI Project Overview\",
  \"uid\": \"devsecops-ai-project-overview\",
  \"version\": 1
}
EOF

# Create scripts/setup-gke.sh
cat <<EOF > scripts/setup-gke.sh
#!/bin/bash

PROJECT_ID=\"your-gcp-project-id\" # Replace with your GCP Project ID
CLUSTER_NAME=\"devsecops-ai-cluster\"
ZONE=\"us-central1-c\"
NUM_NODES=\"3\"

gcloud config set project $PROJECT_ID

gcloud container clusters create $CLUSTER_NAME \\
  --zone $ZONE \\
  --num-nodes $NUM_NODES \\
  --machine-type \"e2-medium\" \\
  --enable-stackdriver-logging \\
  --enable-stackdriver-monitoring

echo \"GKE cluster $CLUSTER_NAME created successfully.\"
EOF

# Create scripts/install-jenkins.sh
cat <<EOF > scripts/install-jenkins.sh
#!/bin/bash

# This script will install Jenkins on a GCE instance or within the GKE cluster.
# For simplicity, this is a placeholder. A real installation would involve:
# 1. Provisioning a VM or setting up a Kubernetes deployment for Jenkins.
# 2. Installing Java and Jenkins.
# 3. Configuring Jenkins plugins and security.

echo \"Placeholder for Jenkins installation script.\"
echo \"Refer to official Jenkins documentation for detailed installation steps.\"
EOF

# Create scripts/install-argocd.sh
cat <<EOF > scripts/install-argocd.sh
#!/bin/bash

# This script will install ArgoCD into the Kubernetes cluster.
# For simplicity, this is a placeholder. A real installation would involve:
# 1. Installing ArgoCD CLI.
# 2. Applying ArgoCD manifests to the Kubernetes cluster.
# 3. Configuring ArgoCD with Git repositories and applications.

echo \"Placeholder for ArgoCD installation script.\"
echo \"Refer to official ArgoCD documentation for detailed installation steps.\"
EOF

chmod +x scripts/*.sh

echo "Project setup script completed. You can now run this script in your terminal."
