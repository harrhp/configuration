#Requires -Modules Microsoft.WinGet.Client, PSDSC, Microsoft.PowerShell.PSResourceGet

$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $false;
Set-StrictMode -Version Latest;

function Install-DscDependencies {
  [CmdletBinding()]
  param ()

  if (!(Get-WinGetPackage -Id "Microsoft.DSC")) {
    Install-WinGetPackage -Id "Microsoft.DSC" -Mode Silent;
  }

  @(
    @{
      Name       = "Microsoft.PowerShell.PSResourceGet"
      Prerelease = $true
    },
    @{
      Name       = "Microsoft.WinGet.Client"
      Prerelease = $false
    },
    @{
      Name       = "PSDSC"
      Prerelease = $false
    }
  ) | ForEach-Object {
    if (!(Get-PSResource -Name $_.Name)) {
      Install-PSResource  -Repository PSGallery -TrustRepository @_ ;
    }
  };
}

class ConfigurationSet : System.Management.Automation.IValidateSetValuesGenerator {
  [string[]] GetValidValues() {
    return Get-Configurations;
  }
}

function Get-Configurations {
  return  Get-ChildItem -Path "src/configurations" -Recurse -Filter "configuration.dsc.yaml" -File | ForEach-Object {
    ($_.Directory.Name -split '-'  | ForEach-Object { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) }) -join ""
  };
}

function Invoke-Configuration {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet([ConfigurationSet])]
    [string[]]
    $Configurations
  )

  $configurationFiles = Resolve-ConfigurationPath -Configurations $Configurations;
  Write-Host "applying configuration from files";
  $configurationFiles | Write-Host;

  Add-LocalResourcesToPath
  $configurationFiles | ForEach-Object {
    Set-PsDscConfig -Inputs $_;
  };
}

function Test-ConfigurationValidity {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet([ConfigurationSet])]
    [string[]]
    $Configurations
  )

  Add-LocalResourcesToPath;
  Resolve-ConfigurationPath -Configurations $Configurations | ForEach-Object {
    Get-PsDscConfig -Inputs $_;
  };
}

function Resolve-ConfigurationPath {
  [CmdletBinding()]
  param (
    [Parameter(Mandatory = $true, Position = 0)]
    [string[]]
    $Configurations
  )

  $configurationDirs = $Configurations | ForEach-Object { $_.ToString() -creplace "([a-z])([A-Z])", '$1-$2' };
  return $configurationDirs | ForEach-Object { Join-Path "src/configurations/*" $_ "configuration.dsc.yaml" -Resolve };
}

function Add-LocalResourcesToPath {
  $env:PSModulePath += ";" + (Resolve-Path "src/resources").Path

}

Export-ModuleMember -Function Invoke-Configuration, Test-ConfigurationValidity, Resolve-ConfigurationPath, Install-DscDependencies, Get-Configurations;
