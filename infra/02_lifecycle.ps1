$PREFIX = "gs://shopwave-etl-518923"

gcloud storage buckets update "$PREFIX-landing" --lifecycle-file=infra/lifecycle_landing.json
foreach ($zone in "processed", "rejected") {
    gcloud storage buckets update "$PREFIX-$zone" --lifecycle-file=infra/lifecycle_audit.json
}