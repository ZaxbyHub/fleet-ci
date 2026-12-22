$ErrorActionPreference = 'Stop'
$source = Get-Content -Raw (Join-Path $PSScriptRoot 'windows.yml')
function Extract-One($pattern) {
  $found = [regex]::Matches($source, $pattern)
  if ($found.Count -ne 1) { throw 'Workflow contract changed; review extraction' }
  [scriptblock]::Create($found[0].Value)
}
$inputs = Extract-One '(?ms)^          \$BaseImage = .*?(?=^          \$ErrorActionPreference = )'
$result = Extract-One '(?ms)^          function Assert-Result\(.*?^          \}'
. $result
$pin = 'example:ltsc2022@sha256:' + ('a' * 64)
$passed = 0
function Check($name, $valid, $image, $limit, $code, $count, $skips) {
  $env:BASE_IMAGE = $image
  $env:FLOOR = $limit
  $accepted = $true
  try {
    & $inputs
    Assert-Result $code $count ([int]$env:FLOOR) $skips
  } catch { $accepted = $false }
  if ($valid -ne $accepted) { throw "Wrong verdict: $name" }
  Write-Host "PASS $name"
  $script:passed++
}
Check exact $true $pin 12 0 12 0
Check extra $true $pin 12 0 13 0
Check mutable $false 'example:ltsc2022' 12 0 12 0
Check short $false ($pin.Substring(0,$pin.Length-1)) 12 0 12 0
Check fractional $false $pin '12.1' 0 12 0
Check subunit $false $pin '0.9' 0 12 0
Check zero $false $pin 0 0 12 0
Check negative $false $pin -1 0 12 0
Check overflow $false $pin '2147483648' 0 12 0
Check failed $false $pin 12 1 12 0
Check partial $false $pin 12 0 11 0
Check skipped $false $pin 12 0 12 1
Check missing $false $pin 12 0 12 $null
Check text $false $pin 12 0 '12' 0
Check boolean $false $pin 12 0 12 $false
Check empty $false $pin 12 0 0 0
@{passed=$passed; skipped=0} | ConvertTo-Json | Set-Content C:/results/fleet-result.json -Encoding ascii
