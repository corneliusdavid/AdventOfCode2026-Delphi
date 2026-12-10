# Deskcheck guest setup: runs in the lane VM after the push and before the run's verb.
#
# Why: the runner's license check gives up after 4 s, and that limit cannot be configured. On a busy host
# (a VMware VM and browsers running beside the lane) a freshly restored lane can need longer than that for its
# first connection out (DNS, the NAT mapping, the TLS certificate checks). This script waits, with long
# limits, until the guest reaches the license service once, so that the runner's own check finds the DNS
# cache, the NAT mapping and the certificate revocation cache warm.
param(
    [string]$GuestRoot,
    [string]$PayloadDir
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$url      = 'https://license.deskcheck.pro'
$deadline = (Get-Date).AddMinutes(10)
$attempt  = 0

while ($true) {
    $attempt++
    $started = Get-Date
    try {
        Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing -TimeoutSec 60 | Out-Null
        $reached = $true
    } catch [System.Net.WebException] {
        # Any HTTP answer (a 404 for the bare host, say) means the service was reached.
        $reached = $null -ne $_.Exception.Response
        if (-not $reached) { $why = $_.Exception.Message }
    } catch {
        $reached = $false
        $why = $_.Exception.Message
    }
    $took = [math]::Round(((Get-Date) - $started).TotalSeconds, 1)
    if ($reached) {
        Write-Output "guest-setup: license service reached on attempt $attempt in $took s"
        exit 0
    }
    Write-Output "guest-setup: attempt $attempt could not reach the license service after $took s: $why"
    if ((Get-Date) -gt $deadline) {
        Write-Output 'guest-setup: gave up after 10 minutes; the run would fail its license check'
        exit 1
    }
    Start-Sleep -Seconds 10
}
