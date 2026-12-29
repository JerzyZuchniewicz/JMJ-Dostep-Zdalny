$ErrorActionPreference = 'Stop'
$msi = (Resolve-Path "./jmj-release/JMJ-$env:JMJ_EDITION-1.0.3-x86_64.msi").Path
$installLog = Join-Path (Resolve-Path './jmj-release').Path 'msi-install.log'
$uninstallLog = Join-Path (Resolve-Path './jmj-release').Path 'msi-uninstall.log'
$exe = Join-Path $env:ProgramFiles 'JMJ Dostęp Zdalny/JMJ Dostęp Zdalny.exe'
$attempted = $false
try {
    $attempted = $true
    $process = Start-Process msiexec.exe -ArgumentList @('/i', "`"$msi`"", '/qn', '/norestart', '/l*v', "`"$installLog`"") -PassThru -Wait
    if ($process.ExitCode -notin @(0, 3010)) { throw "MSI install failed: $($process.ExitCode)" }
    if (-not (Test-Path -LiteralPath $exe)) { throw 'Installed JMJ executable is missing' }
    $version = (& $exe --version | Out-String).Trim()
    if ($version -ne '1.5.4') { throw "Unexpected application version: $version" }
    $role = (& $exe --jmj-edition | Out-String).Trim()
    if ($role -ne $env:JMJ_EDITION) { throw "Invalid installed role: $role" }
    $dir = Split-Path $exe
    $info = Get-Content -LiteralPath (Join-Path $dir 'SOURCE-INFO.json') -Raw | ConvertFrom-Json
    if ($info.edition -ne $role -or $info.source_url -notlike 'https://drive.google.com/file/d/*/view') { throw 'Invalid source offer' }
    foreach ($item in @('ZRODLA-I-LICENCJA.txt', 'SOURCE-INFO.json', 'LICENCE')) {
        $path = Join-Path $dir $item
        if ((Get-FileHash $path).Hash -ne (Get-FileHash "./jmj-release/$item").Hash) { throw "Invalid file: $item" }
    }
    $service = Get-Service -Name 'JMJ Dostęp Zdalny' -ErrorAction Stop
    if ($service.Status -ne 'Running') { throw "JMJ service is not running: $($service.Status)" }
    if ($service.StartType -ne 'Automatic') { throw "JMJ service startup: $($service.StartType)" }
    Write-Output 'JMJ Windows service running with automatic startup: PASS'
    if (-not (Test-Path 'Registry::HKEY_CLASSES_ROOT\jmj-remote\shell\open\command')) {
        throw 'JMJ URI registration is missing'
    }
    Write-Output 'MSI installation, executable version, service and URI registration: PASS'
} finally {
    if ($attempted) {
        $process = Start-Process msiexec.exe -ArgumentList @('/x', "`"$msi`"", '/qn', '/norestart', '/l*v', "`"$uninstallLog`"") -PassThru -Wait
        if ($process.ExitCode -notin @(0, 1605, 3010)) { throw "MSI uninstall failed: $($process.ExitCode)" }
    }
}
if (Get-Service -Name 'JMJ Dostęp Zdalny' -ErrorAction SilentlyContinue) { throw 'JMJ service remains after uninstall' }
if (Test-Path -LiteralPath $exe) { throw 'JMJ executable remains after uninstall' }
Write-Output 'MSI uninstall: PASS'
