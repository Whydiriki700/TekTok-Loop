# Proton WireGuard split tunnel for Master PC (proven 2026-12-30)

Goal: Master PC runs Proton WireGuard (home IP hidden) while Bodhi/Yukii SSH
over Tailscale still enters. Full tunnel (`AllowedIPs = 0.0.0.0/0, ::/0`)
blocks SSH (`proxy closed`). The fix is split tunnel, not allowing an agent IP:
agent public IPs change; the stable lane is Tailscale `100.64.0.0/10`.

## Recipe

1. Source configs: `C:\Osvyn\Documents\Proton WireGuard` (2,047 configs on
   2026-12-30). Chosen cities: Vancouver, Toronto, Sydney, Melbourne, US,
   Hong Kong, Berlin. No Berlin config exists in that folder.
2. Tunnel names must be short. Long names (over the Windows WireGuard limit,
   about 32 chars) are not accepted as plain configs. Proven names:
   `CA-Vancouver-1139`, `CA-Toronto-997`, `AU-Sydney-399`, `AU-Melbourne-389`,
   `HK-HongKong-65`, `US-Ashburn-203`.
3. In each config, replace the peer line with all IPv4 except Tailscale
   `100.64.0.0/10`, and remove IPv6 entirely:
   - `AllowedIPs = 128.0.0.0/1, 0.0.0.0/2, 64.0.0.0/3, 112.0.0.0/4, 104.0.0.0/5, 96.0.0.0/6, 102.0.0.0/7, 101.0.0.0/8, 100.128.0.0/9, 100.0.0.0/10`
   - No `::/0`. The version with `::/0` still blocked SSH.
   - Interface `Address` keeps only the IPv4 `/32`; `DNS` keeps only `10.2.0.1`.
4. Import by copying the edited `.conf` (UTF-8, no BOM) into
   `C:\Program Files\WireGuard\Data\Configurations`. WireGuard Manager
   encrypts it to `.conf.dpapi` and deletes the plain file.
5. Re-import trap: while an old `.conf.dpapi` with the same name exists, a new
   plain `.conf` is ignored (the UI keeps showing the old AllowedIPs). Delete
   the old `.conf.dpapi` files, restart the `WireGuardManager` service, and
   the plain files are encrypted fresh.
6. Proof (2026-12-30 about 02:09 New York): Master activated `AU-Sydney-399`,
   tunnel service RUNNING, and Bodhi SSH entered `DESKTOP-OCRIACQ` while the
   VPN was active.

## Script

`apply-split-tunnel.ps1` regenerates the six tunnels from the source folder.
Run it on Master PC (elevated), then restart WireGuard Manager if any old
`.conf.dpapi` of the same names existed.

Private keys stay on Master PC. Never paste a config with a private key into
chat, memory, or a repo.
