$PROJECT_ID = "shopwave-etl-518923"

# Dataset = carpeta lógica de tablas
bq --location=us-central1 mk --dataset "${PROJECT_ID}:raw"

# Tabla particionada por día y clusterizada
bq mk --table "--schema=infra/orders_schema.json" "--time_partitioning_field=order_ts" "--clustering_fields=store_id,category" "${PROJECT_ID}:raw.orders"