# Ejecutar desde la raíz del repo
foreach ($d in "src", "sql", "dags", "scripts", "docs/adr") {
  New-Item -ItemType Directory -Force $d | Out-Null
  if (-not (Test-Path "$d/.gitkeep")) { New-Item -ItemType File "$d/.gitkeep" | Out-Null }
}
if (-not (Test-Path README.md)) { Set-Content README.md -Encoding utf8 "# ShopWave - GCP Data ETL" }
if (-not (Test-Path .gitignore)) {
  Set-Content .gitignore -Encoding utf8 ".env", ".venv/", "__pycache__/", "*.key", "*-key.json", "credentials*.json", "data/"
}