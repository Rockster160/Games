m

# ["https://ardesian.com/webhooks/local_ping", "http://localhost:3141/webhooks/local_ping"].each do |url|
#   headers = { "Authorization": "Basic #{ENV['PORTFOLIO_AUTH']}" }
#   ::RestClient.post(url, {}, headers)
# rescue StandardError => e
# end

"This is now taken care of on the Desktop itself via a cron job:"

# https://ardesian.com/webhooks/local_ping
# 1717EB5DCD8F6F68DDC7CF825F93B31C

# `C:/ip_pinger.ps1`
# ```
# $endpoint = "https://your.api/notify-ip"
# $token    = "YOUR_API_KEY"

# $logDir  = "C:\ProgramData\ip_pinger"
# $logFile = Join-Path $logDir "ip_pinger.log"
# if (-not (Test-Path $logDir)) { New-Item -Type Directory -Path $logDir | Out-Null }

# # Force modern TLS so HTTPS doesn't fail under SYSTEM/older defaults
# [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# function Log($msg) {
#   Add-Content -Path $logFile -Value ("{0} {1}" -f (Get-Date -Format o), $msg)
# }

# try {
#   Log "START user=$(whoami) host=$env:COMPUTERNAME"
#   $resp = Invoke-WebRequest `
#     -Uri $endpoint `
#     -Method Post `
#     -Headers @{ Authorization = "Token $token" } `
#     -Body "{}" `
#     -ContentType "application/json" `
#     -TimeoutSec 15

#   Log "POST status=$($resp.StatusCode)"
#   exit 0
# } catch {
#   Log ("ERR " + $_.Exception.ToString())
#   exit 1
# }

# ```

# Schedule by running in `cmd`:
# cmd.exe /c 'schtasks /Create /TN IPPinger /SC MINUTE /MO 5 /RU SYSTEM /F /TR "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""C:\ip_pinger.ps1"""'

# Delete Schedule:
# schtasks /Delete /TN "IP Pinger" /F

# Single Run:
# schtasks /Run /TN IPPinger

# Output:
# schtasks /Query /TN IPPinger /V /FO LIST
