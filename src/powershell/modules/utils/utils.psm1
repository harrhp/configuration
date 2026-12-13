$ErrorActionPreference = "Stop";
Set-StrictMode -Version Latest;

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

Export-ModuleMember -Function Invoke-NativeCommand;
