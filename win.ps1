# Rove/Vesper Windows VPS bootstrap: enable OpenSSH Server so the box is reachable headlessly.
# Run from an elevated PowerShell:  irm https://raw.githubusercontent.com/alexkkork/rove-mac/main/win.ps1 | iex
$ErrorActionPreference = 'Continue'
Write-Host '==> Installing OpenSSH Server...' -ForegroundColor Cyan
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 | Out-Null
Write-Host '==> Starting + enabling sshd...' -ForegroundColor Cyan
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
# Make sure password auth is on
$cfg = "$env:ProgramData\ssh\sshd_config"
if (Test-Path $cfg) {
  (Get-Content $cfg) -replace '^#?PasswordAuthentication.*','PasswordAuthentication yes' | Set-Content $cfg
  Restart-Service sshd
}
Write-Host '==> Opening firewall port 22...' -ForegroundColor Cyan
Remove-NetFirewallRule -Name sshd -ErrorAction SilentlyContinue
New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
# Default shell = PowerShell (nicer than cmd over ssh)
New-ItemProperty -Path 'HKLM:\SOFTWARE\OpenSSH' -Name DefaultShell -Value 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' -PropertyType String -Force | Out-Null
$svc = (Get-Service sshd).Status
$ip  = (Invoke-RestMethod -Uri 'https://api.ipify.org' -TimeoutSec 5) 2>$null
Write-Host ''
Write-Host "==> sshd status: $svc" -ForegroundColor Green
Write-Host "==> Connect with:  ssh administrator@$ip" -ForegroundColor Green
Write-Host '==> SSH READY' -ForegroundColor Green
