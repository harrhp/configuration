param (
  [Parameter()]
  [switch]
  $Initialize = $false
)

$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $false;

if ($Initialize) {
  $repoDirPath = Join-Path $HOME "git/configuration";
  New-Item -Path $repoDirPath -ItemType Directory -Force;
  Set-Location -Path $repoDirPath;

  $repoZipUrl = "https://api.github.com/repos/harrhp/configuration/zipball/HEAD";
  $tempFilePath = New-TemporaryFile;
  $tempZipPath = [System.IO.Path]::ChangeExtension($tempFilePath, ".zip");

  Rename-Item -Path $tempFilePath -NewName $tempZipPath;

  $tempDirName = [io.path]::GetFileNameWithoutExtension($tempZipPath);
  $tempDirPath = Join-Path (Split-Path $tempZipPath -Parent) $tempDirName;

  Invoke-WebRequest -Uri $repoZipUrl -OutFile $tempZipPath;
  Expand-Archive -Path $tempZipPath -DestinationPath $tempDirPath;

  $repoTempDirPath = Join-Path $tempDirPath * -Resolve;
  Robocopy.exe $repoTempDirPath $PWD /MIR;
  Remove-Item -Path $tempZipPath, $tempDirPath -Recurse -Force;

  Import-Module "src/powershell/modules/configuration";
  Install-DscDependencies;
}
else {
  Import-Module "src/powershell/modules/configuration";
  Import-Module "src/powershell/modules/utils";

  Invoke-NativeCommand { git init };
  Invoke-NativeCommand { git remote add origin https://github.com/harrhp/configuration.git } -AllowedExitCodes 3;
  Invoke-NativeCommand { git fetch origin main };
  Invoke-NativeCommand { git reset origin/main --hard };
}

Invoke-Configuration @args;
