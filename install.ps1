$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $true;

function Invoke-NativeCommand {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory, Position = 0)]
    [scriptblock] $Command,

    [int[]] $AllowedExitCodes = @(0)
  )

  $previousPreference = $PSNativeCommandUseErrorActionPreference
  try {
    $PSNativeCommandUseErrorActionPreference = $false
    & $Command
    $exitCode = $LASTEXITCODE
  }
  finally {
    $PSNativeCommandUseErrorActionPreference = $previousPreference
  }

  if ($exitCode -notin $AllowedExitCodes) {
    throw "Native command returned exit code $exitCode; allowed codes: $($AllowedExitCodes -join ', ')."
  }
}

Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope Process -Force

$gitDirPath = Join-Path $HOME "git";
$repoDirPath = Join-Path $gitDirPath "configuration";

if (Get-Command git -ErrorAction SilentlyContinue) {
  New-Item -Path $repoDirPath -ItemType Directory -Force;
  Invoke-NativeCommand { git -C $repoDirPath init };
  Invoke-NativeCommand { git -C $repoDirPath remote add origin https://github.com/harrhp/configuration.git } -AllowedExitCodes 3;
  Invoke-NativeCommand { git -C $repoDirPath fetch origin main };
  Invoke-NativeCommand { git -C $repoDirPath reset origin/main --hard };
}
else {
  $repoZipUrl = "https://api.github.com/repos/harrhp/configuration/zipball/HEAD";
  $tempFilePath = New-TemporaryFile;
  $tempZipPath = [System.IO.Path]::ChangeExtension($tempFilePath, ".zip");

  Rename-Item -Path $tempFilePath -NewName $tempZipPath;

  $tempDirName = [io.path]::GetFileNameWithoutExtension($tempZipPath);
  $tempDirPath = Join-Path (Split-Path $tempZipPath -Parent) $tempDirName;

  Invoke-WebRequest -Uri $repoZipUrl -OutFile $tempZipPath;
  Expand-Archive -Path $tempZipPath -DestinationPath $tempDirPath;

  $repoTempDirPath = Join-Path $tempDirPath * -Resolve;
  Invoke-NativeCommand { Robocopy.exe $repoTempDirPath $repoDirPath /MIR } -AllowedExitCodes (0..7);
  Remove-Item -Path $tempZipPath, $tempDirPath -Recurse -Force;
}

$configurationModulePath = Join-Path $repoDirPath "src/powershell/modules/configuration" -Resolve;
Import-Module $configurationModulePath -Force;

Install -RepoRootPath $repoDirPath @args;
