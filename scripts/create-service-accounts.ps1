$project = "shopwave-etl-518923"
# Nombre de la cuenta = descripción
$accounts = @{
  "sa-etl-batch"  = "Batch validator"
  "sa-orders-sim" = "Orders simulator"
}
$existing = gcloud iam service-accounts list --project $project --format="value(email)"

foreach ($name in $accounts.Keys) {
  $email = "$name@$project.iam.gserviceaccount.com"
  if ($existing -contains $email) { Write-Host "Already exists: $email" }
  else { gcloud iam service-accounts create $name --project $project --display-name $accounts[$name] }
}