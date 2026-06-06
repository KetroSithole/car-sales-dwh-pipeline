param(
    [Parameter(Mandatory=$true)]
    [string]$IspacPath,

    [Parameter(Mandatory=$true)]
    [string]$SqlServer,

    [Parameter(Mandatory=$true)]
    [string]$CatalogFolder,

    [Parameter(Mandatory=$true)]
    [string]$ProjectName
)

$wizard = "C:\Program Files\Microsoft SQL Server\160\DTS\Binn\ISDeploymentWizard.exe"

if (-not (Test-Path $wizard)) {
    throw "ISDeploymentWizard.exe not found at expected path: $wizard"
}

if (-not (Test-Path $IspacPath)) {
    throw "Ispac not found: $IspacPath"
}

Write-Host "Starting SSIS deployment..."
Write-Host "Server: $SqlServer"
Write-Host "Folder: $CatalogFolder"
Write-Host "Project: $ProjectName"

& $wizard \
    /Silent \
    /ModelType:Project \
    /SourcePath:"$IspacPath" \
    /DestinationServer:"$SqlServer" \
    /DestinationPath:"/SSISDB/$CatalogFolder/$ProjectName"

if ($LASTEXITCODE -ne 0) {
    throw "SSIS deployment failed with exit code $LASTEXITCODE"
}

Write-Host "SSIS deployment completed successfully."