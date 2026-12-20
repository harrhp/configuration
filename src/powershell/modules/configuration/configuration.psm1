$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $true;
Set-StrictMode -Version Latest;

Import-Module (Join-Path $PSScriptRoot "../utils" -Resolve) -Force;

enum Device {
  Desktop = 1
  Desktop2
  Laptop
  Lenovo
  Vostro
  WorkLaptop
}

enum Configuration {
  BasePackages = 1
  BaseHomePackages
  Brave
  BraveNotMy
  Sshd
  SelfSignedCert
  WindowsSettings
  Antivirus
  Printer
  UninstallBloat
  Dev
  MyDevice
  UacNoPrompt
  UacRequireCred
  Firewall
  Reconcile
  Desktop
  Desktop2
  Laptop
  Lenovo
  Vostro
  Scratchpad
  Cleanup
}

function PrepareWingetConfigure {
  Start-Process -FilePath winget -ArgumentList "configure --enable" -WindowStyle Hidden -Wait;
  do {
    Invoke-NativeCommand { winget install --id "Microsoft.VCRedist.2015+.x64" -e -s winget --no-upgrade } -AllowedExitCodes (-1978335135, -1978335230);
  } while ($LASTEXITCODE -eq -1978335230)
}

function FixWingetModules {
  param (
    [Parameter(Mandatory)]
    [string]
    $localModulesPath
  )

  $wingetModulesPath = Join-Path $env:LOCALAPPDATA "Microsoft/WinGet/Configuration/Modules";
  New-Item -Path $wingetModulesPath -ItemType Directory -Force | Out-Null;
  $modulesToInstall = ("FileContentDsc", "MyResources");
  $modulePaths = $modulesToInstall | ForEach-Object {
    [PSCustomObject]@{
      src  = Join-Path $localModulesPath $_ -Resolve
      dest = Join-Path $wingetModulesPath $_
    }
  }
  Write-Host "copying local modules to winget modules path";
  $modulePaths | Format-Table src, dest -Wrap -AutoSize;
  $modulePaths | ForEach-Object { Invoke-NativeCommand { Robocopy.exe $_.src $_.dest /MIR; } -AllowedExitCodes (0..7) } | Out-Null;

  $modulesToRemove = ("Microsoft.WinGet.Client", "Microsoft.WinGet.DSC");
  $modulesToRemove | ForEach-Object { Remove-Item -Path (Join-Path $wingetModulesPath $_) -Recurse -Force -ErrorAction SilentlyContinue };
}

function ClearWingetCachedModules {
  Get-ChildItem  -Path (Join-Path $env:LOCALAPPDATA "Microsoft/WinGet/Configuration/Modules") | Remove-Item -Recurse -Force;
}

function Install {
  [CmdletBinding(DefaultParameterSetName = "Device")]
  param (
    [Parameter(Mandatory = $true, Position = 0, ParameterSetName = "Device")]
    [Device]
    $Device,
    [Parameter(Mandatory = $true, Position = 0, ParameterSetName = "Generic")]
    [Configuration[]]
    $Configurations,
    [Parameter()]
    [string]
    $RepoRootPath = $PWD
  )

  $PSNativeCommandUseErrorActionPreference = $false;

  PrepareWingetConfigure;

  $homeBaseConfigurations = (
    [Configuration]::Cleanup,
    [Configuration]::SelfSignedCert,
    [Configuration]::WindowsSettings,
    [Configuration]::Antivirus,
    [Configuration]::BasePackages,
    [Configuration]::Sshd,
    [Configuration]::UninstallBloat,
    [Configuration]::Reconcile
  );

  $homeConfigurations = $homeBaseConfigurations + (
    [Configuration]::BaseHomePackages,
    [Configuration]::Firewall,
    [Configuration]::Brave
  );

  $myDeviceConfigurations = $homeConfigurations + (
    [Configuration]::Dev,
    [Configuration]::MyDevice,
    [Configuration]::UacNoPrompt
  );

  $notMyDeviceConfigurations = $homeConfigurations + (
    [Configuration]::BraveNotMy,
    [Configuration]::UacRequireCred
  );

  if ($Configurations) {
    $effectiveConfigurations = $Configurations;
  }
  else {
    $effectiveConfigurations = switch ($Device) {
      Desktop { $homeBaseConfigurations + [Configuration]::Desktop }
      Desktop2 { $myDeviceConfigurations + ([Configuration]::Desktop2) }
      Laptop { $myDeviceConfigurations + [Configuration]::Laptop }
      Lenovo { $notMyDeviceConfigurations + [Configuration]::Lenovo }
      Vostro { $notMyDeviceConfigurations + [Configuration]::Vostro }
      WorkLaptop { [Configuration]::BasePackages, [Configuration]::Dev }
    };
  }

  Write-Host "determined effectiveConfigurations";
  $effectiveConfigurations | Write-Host;

  $configurationDirs = $effectiveConfigurations | ForEach-Object { $_.ToString() -creplace "([a-z])([A-Z])", '$1-$2' };

  $dscRootPath = Join-Path $RepoRootPath "src";
  $configurationFiles = $configurationDirs | ForEach-Object { Join-Path $dscRootPath $_ | Join-Path -ChildPath "configuration.dsc.yaml" -Resolve };

  Write-Host "applying configuration from files";
  $configurationFiles | Write-Host;


  $localModulesPath = Join-Path $RepoRootPath "src/powershell/modules";
  FixWingetModules $localModulesPath;
  $configurationFiles | ForEach-Object { winget configure --verbose --accept-configuration-agreements --file $_; };
}

Export-ModuleMember -Function Install, ClearWingetCachedModules;
