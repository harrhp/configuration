$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $false;
Set-StrictMode -Version Latest;

function Install-DscDependencies {
  $psResources = @(
    @{
      Name       = "Microsoft.PowerShell.PSResourceGet"
      Prerelease = $true
    },
    @{
      Name       = "Microsoft.WinGet.Client"
      Prerelease = $false
    }
  );

  $psResources | ForEach-Object {
    if (!(Get-PSResource -Name $_.Name -ErrorAction SilentlyContinue)) {
      Install-PSResource  -Repository PSGallery -TrustRepository @_ ;
    }
  };

  $wingetPackages = @(
    @{
      Id = "Microsoft.DSC"
    },
    @{
      Id = "OpenDsc.Resources"
    }
  );

  $wingetPackages | ForEach-Object {
    if (!(Get-WinGetPackage -Id $_.Id -MatchOption EqualsCaseInsensitive)) {
      Install-WinGetPackage -Id $package.Id -Mode Silent -InstallerType Zip;
    }
  };
}

# function Invoke-ConfigurationResource {
#   param(
#     [Parameter(Mandatory)]
#     [hashtable] $Resource,
#     [Parameter(Mandatory)]
#     [string] $LogPath
#   )
#   $json = $Resource.properties | ConvertTo-Json -Depth 100 -Compress;
#   $arguments = @(
#     "--trace-level",
#     "trace",
#     "--trace-format",
#     "default",
#     "--progress-format",
#     "json",
#     "resource",
#     "set",
#     "--resource",
#     $($Resource.type),
#     "--input",
#     $json
#   );
#   if ($Resource["metadata"]?["winget"]?["securityContext"] -ne "elevated") {
#     $exe = "dsc";
#   }
#   else {
#     $exe = "sudo";
#     $arguments = @("dsc") + @($arguments);
#   }

#   & $exe @arguments 2>&1 | Tee-Object -FilePath $LogPath;
# }

# function Invoke-Configuration {
#   [CmdletBinding()]
#   param(
#     [Parameter(Mandatory, Position = 0)]
#     [string] $Path
#   )

#   $Path = Resolve-Path $Path;
#   Import-Module PSDSC -ErrorAction Stop;
#   Import-Module (Join-Path $PSScriptRoot "..\utils\utils.psm1") -ErrorAction Stop;
#   Add-LocalResourcesToPath;
#   $resolvedJson = dsc config resolve --file $Path --output-format json;
#   $resolvedConfiguration = $resolvedJson | ConvertFrom-Json -Depth 100 -AsHashtable;
#   $logPath = "logs/log-$(Get-Date -Format yyyy-MM-dd-HH-mm-ss-fff)"
#   New-Item -Path $logPath -ItemType File -Force | Out-Null;
#   foreach ($resource in $resolvedConfiguration.resources) {
#     Invoke-ConfigurationResource -Resource $resource -LogPath $logPath;
#   }
# }

function Invoke-Configuration {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory, Position = 0)]
    [string] $Path
  )

  Add-LocalResourcesToPath;
  $logPath = "logs/log-$(Get-Date -Format yyyy-MM-dd-HH-mm-ss-fff)"
  New-Item -Path $logPath -ItemType File -Force | Out-Null;
  dsc --trace-level trace config set --file $Path 2>&1 --output-format yaml | Tee-Object -FilePath $logPath;
}

function Add-LocalResourcesToPath {
  $env:PSModulePath += ";" + (Resolve-Path "src/resources").Path
}

Export-ModuleMember -Function *;

