$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

Write-Host "==> Building Chrome extension..."
Push-Location $root
npm run build
Pop-Location

Write-Host "==> Building agy-browse.exe..."
Push-Location (Join-Path $root "rust")
$toolchains = rustup toolchain list 2>$null
if ($toolchains -match "stable-x86_64-pc-windows-msvc") {
  cargo +stable-x86_64-pc-windows-msvc build --release --bin agy-browse
} else {
  cargo build --release --bin agy-browse
}
Pop-Location

# Stop running agy-browse relay cleanly before replacing bin\agy-browse.exe
$tokenPath = Join-Path $env:USERPROFILE ".local\share\agy-browse\relay-token"
if (Test-Path $tokenPath) {
  $token = (Get-Content $tokenPath -Raw).Trim()
  if ($token) {
    try {
      Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:19888/shutdown" -Headers @{ Authorization = "Bearer $token" } -TimeoutSec 3 | Out-Null
      Start-Sleep -Milliseconds 500
    } catch {}
  }
}

$binDir = Join-Path $root "bin"
$binExe = Join-Path $binDir "agy-browse.exe"
$binOld = Join-Path $binDir "agy-browse.exe.old"
New-Item -ItemType Directory -Force -Path $binDir | Out-Null

# On Windows, an active MCP proxy (`agy-browse.exe mcp`) locks the file against overwrite,
# but NTFS allows renaming a running executable before copying the new binary into place.
if (Test-Path $binOld) {
  Remove-Item $binOld -Force -ErrorAction SilentlyContinue
}
if (Test-Path $binExe) {
  try {
    Copy-Item (Join-Path $root "rust\target\release\agy-browse.exe") $binExe -Force -ErrorAction Stop
  } catch {
    Move-Item $binExe $binOld -Force
    Copy-Item (Join-Path $root "rust\target\release\agy-browse.exe") $binExe -Force
  }
} else {
  Copy-Item (Join-Path $root "rust\target\release\agy-browse.exe") $binExe -Force
}

$pluginDst = Join-Path $env:USERPROFILE ".gemini\config\plugins\agy-browse"
New-Item -ItemType Directory -Force -Path $pluginDst | Out-Null
Copy-Item (Join-Path $root "plugin\*") $pluginDst -Recurse -Force

# Write portable resolved path into installed plugin's mcp_config.json
$mcpConfig = @{
  mcpServers = @{
    "agy-browse" = @{
      command = $binExe
      args = @("mcp")
    }
  }
} | ConvertTo-Json -Depth 5
Set-Content -Path (Join-Path $pluginDst "mcp_config.json") -Value $mcpConfig -Encoding UTF8

Write-Host "==> Done!"
Write-Host "Binary:    $binExe"
Write-Host "Extension: $(Join-Path $root 'dist')"
Write-Host "Plugin:    $pluginDst"
