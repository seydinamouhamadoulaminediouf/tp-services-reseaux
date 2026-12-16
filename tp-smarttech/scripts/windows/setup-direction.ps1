#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
if (-not (Get-LocalGroup -Name 'Direction' -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name 'Direction' -Description 'Direction SMARTTECH' | Out-Null
}
if (-not (Get-LocalUser -Name 'dg' -ErrorAction SilentlyContinue)) {
    $mdp = Read-Host "Mot de passe de dg" -AsSecureString
    New-LocalUser -Name 'dg' -Password $mdp -PasswordNeverExpires | Out-Null
}
if (-not (Get-LocalGroupMember -Group 'Direction' | Where-Object { $_.Name -like '*\dg' })) {
    Add-LocalGroupMember -Group 'Direction' -Member 'dg'
}
New-Item -ItemType Directory -Path 'C:\Partages\Direction' -Force | Out-Null
icacls 'C:\Partages\Direction' /inheritance:r /grant '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' 'Direction:(OI)(CI)M' | Out-Null
Set-SmbServerConfiguration -EnableSMB1Protocol $false -RequireSecuritySignature $true -Force
if (-not (Get-SmbShare -Name 'Direction' -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name 'Direction' -Path 'C:\Partages\Direction' -FullAccess 'Direction' -EncryptData $true | Out-Null
}
if (-not (Get-NetFirewallRule -DisplayName 'TP SMB 445 reseau TP' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'TP SMB 445 reseau TP' -Direction Inbound -Protocol TCP -LocalPort 445 -RemoteAddress 192.168.56.0/24 -Action Allow -Profile Any | Out-Null
}
Write-Host "Partage Direction pret." -ForegroundColor Green
