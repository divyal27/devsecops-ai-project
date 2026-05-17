#!/bin/bash

PROJECT_ID=\"your-gcp-project-id\" # Replace with your GCP Project ID
CLUSTER_NAME=\"devsecops-ai-cluster\"
ZONE=\"us-central1-c\"
NUM_NODES=\"3\"

gcloud config set project 

gcloud container clusters create  \
  --zone  \
  --num-nodes  \
  --machine-type \"e2-medium\" \
  --enable-stackdriver-logging \
  --enable-stackdriver-monitoring

echo \"GKE cluster  created successfully.\"
