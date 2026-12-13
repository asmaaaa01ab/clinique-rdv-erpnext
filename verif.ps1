$base = "http://clinique.localhost:8000"
$sec  = Read-Host "Mot de passe Administrator" -AsSecureString
$plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
           [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
Invoke-RestMethod -Uri "$base/api/method/login" -Method Post `
  -Body @{ usr = "Administrator"; pwd = $plain } -SessionVariable s | Out-Null
function Get-Res($dt, $fields) {
  $q = @{ fields = (ConvertTo-Json -InputObject @($fields) -Compress); limit_page_length = 100 }
  $url = "$base/api/resource/" + [uri]::EscapeDataString($dt)
  (Invoke-RestMethod -Uri $url -Body $q -WebSession $s).data
}

"=== Medical Department ==="
Get-Res "Medical Department" @("name") | Format-Table | Out-String

"=== Appointment Type ==="
Get-Res "Appointment Type" @("name","default_duration") | Format-Table | Out-String

"=== Healthcare Practitioner ==="
Get-Res "Healthcare Practitioner" @("name","practitioner_name","department","status") | Format-Table | Out-String

"=== Practitioner Schedule ==="
Get-Res "Practitioner Schedule" @("name") | Format-Table | Out-String

"=== Patient Appointment ==="
Get-Res "Patient Appointment" @("name","patient_name","practitioner_name","appointment_date","appointment_time","duration","status") | Format-Table | Out-String