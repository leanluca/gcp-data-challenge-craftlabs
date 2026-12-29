$PROJECT_ID = "shopwave-etl-518923"
$REGION     = "us-central1"
$PUSH_SA    = "sa-pubsub-push@$PROJECT_ID.iam.gserviceaccount.com"

gcloud pubsub topics create landing-events --project=$PROJECT_ID

# Let Cloud Storage publish to the topic
$GCS_SA = gcloud storage service-agent --project=$PROJECT_ID
gcloud pubsub topics add-iam-policy-binding landing-events --project=$PROJECT_ID --member="serviceAccount:$GCS_SA" --role="roles/pubsub.publisher"

# Identity used to call the private service
gcloud iam service-accounts create sa-pubsub-push --project=$PROJECT_ID
gcloud run services add-iam-policy-binding shopwave-validator --project=$PROJECT_ID --region=$REGION --member="serviceAccount:$PUSH_SA" --role="roles/run.invoker"

$URL = gcloud run services describe shopwave-validator --project=$PROJECT_ID --region=$REGION --format="value(status.url)"
gcloud pubsub subscriptions create landing-events-push --project=$PROJECT_ID --topic=landing-events --push-endpoint=$URL --push-auth-service-account=$PUSH_SA --ack-deadline=60

gcloud storage buckets notifications create "gs://$PROJECT_ID-landing" --topic="projects/$PROJECT_ID/topics/landing-events" --event-types=OBJECT_FINALIZE --payload-format=json