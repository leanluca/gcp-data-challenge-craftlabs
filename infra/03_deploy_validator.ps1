$PROJECT_ID = "shopwave-etl-518923"
$REGION     = "us-central1"
$SA         = "sa-etl-batch@$PROJECT_ID.iam.gserviceaccount.com"

# Enable required services
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com pubsub.googleapis.com --project=$PROJECT_ID

# Allow the default build account to build from source
$NUMBER = gcloud projects describe $PROJECT_ID --format="value(projectNumber)"
gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:$NUMBER-compute@developer.gserviceaccount.com" --role="roles/run.builder"

# Runtime account: read, write and delete objects in these buckets only
foreach ($zone in "landing", "processed", "rejected") {
    gcloud storage buckets add-iam-policy-binding "gs://$PROJECT_ID-$zone" --member="serviceAccount:$SA" --role="roles/storage.objectUser"
}

gcloud run deploy shopwave-validator --source=validator --project=$PROJECT_ID --region=$REGION --service-account=$SA --no-allow-unauthenticated --max-instances=2 --set-env-vars="PROCESSED_BUCKET=$PROJECT_ID-processed,REJECTED_BUCKET=$PROJECT_ID-rejected"