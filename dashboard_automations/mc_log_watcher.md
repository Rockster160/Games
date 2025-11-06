`C:/log_watcher.ps1`

```powershell
# Tail Minecraft latest.log and POST each new line

$logPath  = "C:\Users\Owner\Desktop\Ours\logs\latest.log"  # adjust if needed
$endpoint = "https://your.api/mc-log"
$token    = "YOUR_API_KEY"

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function PostLine($line) {
  try {
    Invoke-RestMethod `
      -Uri $endpoint `
      -Method Post `
      -Headers @{ Authorization = "Token $token" } `
      -Body (@{ line = $line; host = $env:COMPUTERNAME; ts = (Get-Date).ToString("o") } |
             ConvertTo-Json) `
      -ContentType "application/json" `
      -TimeoutSec 10 | Out-Null
  } catch {}
}

while ($true) {
  try {
    if (-not (Test-Path $logPath)) { Start-Sleep 5; continue }
    # -Wait tails; when the file is rotated/recreated, the stream ends → loop reopens it
    Get-Content -Path $logPath -Encoding UTF8 -Tail 0 -Wait |
      ForEach-Object { if ($_ -and $_.Length) { PostLine $_ } }
  } catch {
    Start-Sleep 2
  }
}
```

Run at boot:

Run as Administrator: Powershell

```powershell
cmd.exe /c 'schtasks /Create /TN LogWatcher /SC ONSTART /RU SYSTEM /F /TR "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""C:\log_watcher.ps1"""'

schtasks /Run /TN LogWatcher
```
