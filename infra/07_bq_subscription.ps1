$PROJECT_ID = "shopwave-etl-518923"
gcloud config set project $PROJECT_ID
$NUMBER = gcloud projects describe $PROJECT_ID --format="value(projectNumber)"
$MEMBER = "serviceAccount:service-$NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com"

# Permisos previos: escribir en la tabla y en la DLQ
bq add-iam-policy-binding "--member=$MEMBER" "--role=roles/bigquery.dataEditor" "${PROJECT_ID}:raw.orders"
gcloud pubsub topics add-iam-policy-binding orders-dlq --member=$MEMBER --role=roles/pubsub.publisher

# Suscripción: escribe directo en BigQuery; tras 5 intentos fallidos va a la DLQ
gcloud pubsub subscriptions create orders-bq-sub --topic=orders --bigquery-table="$PROJECT_ID.raw.orders" --use-table-schema --write-metadata --dead-letter-topic=orders-dlq --max-delivery-attempts=5 --expiration-period=never

# Permite retirar de la suscripción los mensajes enviados a la DLQ
gcloud pubsub subscriptions add-iam-policy-binding orders-bq-sub --member=$MEMBER --role=roles/pubsub.subscriber