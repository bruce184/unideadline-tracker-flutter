param(
  [ValidateSet("auto", "chrome", "android")]
  [string]$Device = "auto"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$appDir = Join-Path $root "app"
$envPath = Join-Path $appDir ".env"

if (-not (Test-Path $envPath)) {
  throw "Missing app/.env. Copy app/.env.example to app/.env and fill public Flutter config."
}

$envValues = @{}
Get-Content $envPath | ForEach-Object {
  $line = $_.Trim()
  if ($line.Length -eq 0 -or $line.StartsWith("#")) {
    return
  }

  $parts = $line.Split("=", 2)
  if ($parts.Count -ne 2) {
    return
  }

  $envValues[$parts[0].Trim()] = $parts[1].Trim().Trim('"').Trim("'")
}

$requiredKeys = @("SUPABASE_URL", "SUPABASE_ANON_KEY")
foreach ($key in $requiredKeys) {
  if (-not $envValues.ContainsKey($key) -or [string]::IsNullOrWhiteSpace($envValues[$key])) {
    throw "Missing $key in app/.env"
  }
}

$targetDevice = $Device
if ($targetDevice -eq "auto") {
  $targetDevice = "chrome"
}

$apiBaseUrl = $envValues["API_BASE_URL"]
if ($targetDevice -eq "chrome" -and $envValues.ContainsKey("API_BASE_URL_WEB")) {
  $apiBaseUrl = $envValues["API_BASE_URL_WEB"]
}
if ($targetDevice -eq "android" -and $envValues.ContainsKey("API_BASE_URL_ANDROID")) {
  $apiBaseUrl = $envValues["API_BASE_URL_ANDROID"]
}

if ([string]::IsNullOrWhiteSpace($apiBaseUrl)) {
  throw "Missing API_BASE_URL, API_BASE_URL_WEB, or API_BASE_URL_ANDROID in app/.env"
}

Push-Location $appDir
try {
  Write-Host "Running Flutter on $targetDevice with API $apiBaseUrl"

  flutter run -d $targetDevice `
    --dart-define=SUPABASE_URL=$($envValues["SUPABASE_URL"]) `
    --dart-define=SUPABASE_ANON_KEY=$($envValues["SUPABASE_ANON_KEY"]) `
    --dart-define=API_BASE_URL=$apiBaseUrl
}
finally {
  Pop-Location
}
