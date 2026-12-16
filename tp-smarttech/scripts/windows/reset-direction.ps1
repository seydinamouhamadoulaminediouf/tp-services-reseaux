#Requires -RunAsAdministrator
$ErrorActionPreference = 'SilentlyContinue'
Remove-SmbShare -Name 'Direction' -Force
Remove-NetFirewallRule -DisplayName 'TP SMB 445 reseau TP'
Remove-LocalUser -Name 'dg'
Remove-LocalGroup -Name 'Direction'
Remove-Item 'C:\Partages\Direction' -Recurse -Force
Get-DnsClientNrptRule | Where-Object { $_.Namespace -contains '.glsi.lan' } | Remove-DnsClientNrptRule -Force
Set-SmbServerConfiguration -RequireSecuritySignature $false -Force
Write-Host 'PC Windows remis en etat.' -ForegroundColor Green
