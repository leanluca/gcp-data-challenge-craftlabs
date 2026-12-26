$project = "shopwave-etl-518923"
$secret = "orders-api-key"
$member = "serviceAccount:sa-orders-sim@$project.iam.gserviceaccount.com"

$existing = gcloud secrets list --project $project --format="value(name.basename())"
if ($LASTEXITCODE -ne 0) { throw "Cannot list secrets" }

if ($existing -notcontains $secret) {
  # Clave aleatoria de 32 bytes
  $bytes = New-Object byte[] 32
  [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $tmp = [IO.Path]::GetTempFileName()
  try {
    [IO.File]::WriteAllText($tmp, [Convert]::ToBase64String($bytes))
    gcloud secrets create $secret --project $project --replication-policy=automatic --data-file=$tmp
  } finally { Remove-Item $tmp }
}

# Menor privilegio: lectura solo de este secreto
gcloud secrets add-iam-policy-binding $secret --project $project --member=$member --role="roles/secretmanager.secretAccessor"