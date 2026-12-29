gcloud config set project shopwave-etl-518923
gcloud services enable pubsub.googleapis.com cloudscheduler.googleapis.com bigquery.googleapis.com

gcloud pubsub topics create orders
gcloud pubsub topics create orders-dlq

# Retiene 7 días los mensajes fallidos y no expira por inactividad
gcloud pubsub subscriptions create orders-dlq-sub --topic=orders-dlq --message-retention-duration=7d --expiration-period=never