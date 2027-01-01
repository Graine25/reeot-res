# Puts new packages into a copy of the branch reeot-fx, where the updater of the game finds them. It
# writes only there and uploads nothing.
#
#   git clone --depth 1 -b reeot-fx https://github.com/Graine25/reeot-res <folder>
#   tools/publish.ps1 -Branch <folder>
#
# First raise the number in packages/number.txt, put the date below it, and build. Packages with parts
# copied from the game are left out, players get those with the program. What the branch has of the
# program stays as it is, and so do packages that were not built here.
#
# -Format is for packages that older programs can't use. It has to be kContentFormat of the game.
param(
  [Parameter(Mandatory)] [string] $Branch,
  [string] $Packages,
  [int] $Format
)
$ErrorActionPreference = 'Stop'
$repository = Split-Path $PSScriptRoot
if (-not $Packages) {
  $Packages = Join-Path $repository 'build/packages'
}
$source = (Resolve-Path $Packages).Path
$target = (Resolve-Path $Branch).Path
$list = Join-Path $target 'release.txt'
$lines = @(if (Test-Path $list) { Get-Content $list -Encoding utf8 | Where-Object { $_ } })
$old = @($lines | Where-Object { $_ -match "^content`t\d+`t[^`t]*`t\d+" } | Select-Object -First 1)
if (-not $old -or $lines[0] -ne "reeot-release`t1") {
  throw "$target is no copy of the branch reeot-fx"
}
$old = $old[0] -split "`t"

$number, $date = Get-Content (Join-Path $repository 'packages/number.txt') -TotalCount 2
if ($number -notmatch '^\d+$') {
  throw 'The first line of packages/number.txt has to be a number'
}
if ($date -notmatch '^\d{4}-\d\d-\d\d$') {
  throw 'The second line of packages/number.txt has to be a date like 2026-12-27'
}
$built = Get-Content (Join-Path $source 'number.txt') -TotalCount 1
if ($built -ne $number) {
  throw "The packages were built as number $built and not $number"
}
if ([int] $old[1] -ge [int] $number) {
  throw "The branch has the number $($old[1]) already. Raise packages/number.txt"
}
if (-not $Format) {
  $Format = $old[3]
}

$files = [ordered] @{}
foreach ($line in $lines -match "^file`t") {
  $files[($line -split "`t")[1]] = $line
}
foreach ($package in Get-ChildItem $source -File -Filter *.pkz) {
  $manifest = Join-Path $repository "packages/$($package.BaseName).manifest"
  if ((Test-Path $manifest) -and
      (Select-String $manifest -Pattern '^\w+ \S+ from \S+\.(pak|pkz)' -Quiet)) {
    "$($package.Name) has parts of the game and is left out"
    continue
  }
  $hash = (Get-FileHash $package.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
  $line = "file`treeot-fx/$($package.Name)`t$($package.Name)`t$($package.Length)`t$hash"
  if ($files["reeot-fx/$($package.Name)"] -eq $line) {
    "$($package.Name) is as before"
    continue
  }
  Copy-Item $package.FullName $target -Force
  $files["reeot-fx/$($package.Name)"] = $line
  "$($package.Name) is new"
}

# Players download all of it, so everything has to be there as the list says.
foreach ($line in $files.Values) {
  $place, $name, $size, $hash = ($line -split "`t")[1..4]
  $file = Join-Path $target $name
  if (-not (Test-Path $file) -or
      (Get-FileHash $file -Algorithm SHA256).Hash.ToLowerInvariant() -ne $hash) {
    throw "$name is not in $target as release.txt says"
  }
}
$result = @($lines[0]) + @($lines -match "^program`t") +
  "content`t$number`t$number`t$Format`t$date" + @($files.Values)
[IO.File]::WriteAllText($list, (($result -join "`n") + "`n"), (New-Object Text.UTF8Encoding $false))
"Number $number is in $target. Commit and push it, and players get it"
