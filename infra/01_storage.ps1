$PROJECT_ID = "shopwave-etl-518923"
$REGION     = "us-central1"

foreach ($zone in "landing", "processed", "rejected") {
    # Bucket names are global, so we prefix them with the project ID
    gcloud storage buckets create "gs://$PROJECT_ID-$zone" `
        --project=$PROJECT_ID `
        --location=$REGION `
        --uniform-bucket-level-access `
        --public-access-prevention
}