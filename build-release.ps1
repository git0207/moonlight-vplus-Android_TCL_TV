$ErrorActionPreference = 'Stop'

# Windows DPAPI credentials are local to this computer and user account.
$credentialPath = Join-Path $PSScriptRoot 'signing/release-credential.xml'
$credential = Import-Clixml -LiteralPath $credentialPath
if ($credential -isnot [System.Management.Automation.PSCredential]) {
    throw 'Invalid local release credential.'
}

$signingEnvironment = @{
    KEYSTORE_PATH = Join-Path $PSScriptRoot 'signing/moonlight-vplus-tcl-release.p12'
    KEYSTORE_PASSWORD = $credential.GetNetworkCredential().Password
    KEY_ALIAS = $credential.UserName
    KEY_PASSWORD = $credential.GetNetworkCredential().Password
}
$previousEnvironment = @{}

Push-Location $PSScriptRoot
try {
    foreach ($name in $signingEnvironment.Keys) {
        $previousEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
        [Environment]::SetEnvironmentVariable($name, $signingEnvironment[$name], 'Process')
    }

    & ./gradlew.bat :app:assembleNonRootRelease --no-daemon --max-workers=2 '-Pkotlin.incremental=false'
    if ($LASTEXITCODE -ne 0) {
        throw "Release build failed (exit code $LASTEXITCODE)."
    }

    $releaseDirectory = Join-Path $PSScriptRoot 'app/build/outputs/apk/nonRoot/release'
    $metadata = Get-Content (Join-Path $releaseDirectory 'output-metadata.json') -Raw | ConvertFrom-Json
    Write-Output "Signed APK: $(Join-Path $releaseDirectory $metadata.elements[0].outputFile)"
}
finally {
    foreach ($name in $previousEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previousEnvironment[$name], 'Process')
    }
    $signingEnvironment.Clear()
    $credential = $null
    Pop-Location
}
