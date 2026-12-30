# Proton WireGuard split tunnel: all IPv4 except Tailscale 100.64.0.0/10, no IPv6.
# Run elevated on Master PC. Private keys never leave the PC.
$src = 'C:\Osvyn\Documents\Proton WireGuard'
$dst = 'C:\Program Files\WireGuard\Data\Configurations'
$allowed = 'AllowedIPs = 128.0.0.0/1, 0.0.0.0/2, 64.0.0.0/3, 112.0.0.0/4, 104.0.0.0/5, 96.0.0.0/6, 102.0.0.0/7, 101.0.0.0/8, 100.128.0.0/9, 100.0.0.0/10'
$map = @{
  'Canada-Vancouver-CA1139-CA-1139.conf'       = 'CA-Vancouver-1139.conf'
  'Canada-Toronto-CA997-CA-997.conf'           = 'CA-Toronto-997.conf'
  'Australia-Sydney-AU399-AU-399.conf'         = 'AU-Sydney-399.conf'
  'Australia-Melbourne-AU389-AU-389.conf'      = 'AU-Melbourne-389.conf'
  'Hong-Kong-Hong-Kong-HK65-HK-65.conf'        = 'HK-HongKong-65.conf'
  'United-States-Ashburn-US-VA203-US-VA-203.conf' = 'US-Ashburn-203.conf'
}
foreach ($k in $map.Keys) {
  $text = Get-Content (Join-Path $src $k) -Raw
  $text = $text -replace '(?m)^AllowedIPs\s*=.*$', $allowed
  $text = $text -replace '10\.2\.0\.2/32, 2a07:b944::2:2/128', '10.2.0.2/32'
  $text = $text -replace '10\.2\.0\.1, 2a07:b944::2:1', '10.2.0.1'
  # Old encrypted copy makes the manager ignore the new plain file: remove it.
  Remove-Item (Join-Path $dst ($map[$k] + '.dpapi')) -Force -ErrorAction SilentlyContinue
  [IO.File]::WriteAllText((Join-Path $dst $map[$k]), $text, (New-Object Text.UTF8Encoding($false)))
  Write-Output "SPLIT $($map[$k])"
}
Restart-Service WireGuardManager -Force
Write-Output 'WireGuard Manager restarted; plain configs re-encrypted.'
