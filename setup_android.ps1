# Run once from PowerShell when Android platform files are not present.
# Uses the installed Flutter version to create compatible native build files.
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter was not found. Install Flutter and add it to PATH."
}
if (-not (Test-Path ".\android\app\src\main\AndroidManifest.xml")) {
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ("pantry_" + [guid]::NewGuid().ToString("N"))
    try {
        flutter create --platforms android --org com.usek --project-name pocket_pantry --no-pub "$temp"
        if ($LASTEXITCODE -ne 0) { throw "Flutter create failed." }
        Copy-Item (Join-Path $temp "android") "." -Recurse
        if (Test-Path (Join-Path $temp ".metadata")) {
            Copy-Item (Join-Path $temp ".metadata") ".metadata"
        }
    } finally {
        if (Test-Path $temp) { Remove-Item $temp -Recurse -Force }
    }
}

$manifest = ".\android\app\src\main\AndroidManifest.xml"
$content = Get-Content $manifest -Raw
if ($content -notmatch 'android.permission.INTERNET') {
    $content = $content.Replace('<application', '<uses-permission android:name="android.permission.INTERNET" />' + [Environment]::NewLine + '    <application')
}
$content = $content.Replace('android:label="pocket_pantry"', 'android:label="PocketPantry"')
Set-Content -Path $manifest -Value $content -Encoding utf8
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "Dependency installation failed." }
Write-Host "Android setup complete." -ForegroundColor Green
