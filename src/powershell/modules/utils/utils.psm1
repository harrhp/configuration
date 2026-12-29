$ErrorActionPreference = "Stop";
$PSNativeCommandUseErrorActionPreference = $true;
Set-StrictMode -Version Latest;

function Invoke-NativeCommand {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory, Position = 0)]
    [scriptblock] $Command,
    [int[]] $AllowedExitCodes = @(),
    [switch] $AllowAnyExitCode = $false
  )

  $AllowedExitCodes = @(0) + $AllowedExitCodes

  $contextVariables = [System.Collections.Generic.List[System.Management.Automation.PSVariable]]::new()
  $contextVariables.Add(
    [System.Management.Automation.PSVariable]::new(
      'PSNativeCommandUseErrorActionPreference',
      $false
    )
  )

  $Command.InvokeWithContext(@{}, $contextVariables, @());

  if ($LASTEXITCODE -notin $AllowedExitCodes -and !$AllowAnyExitCode) {
    throw "Native command returned exit code $LASTEXITCODE; allowed codes: $($AllowedExitCodes -join ', ')."
  }
}

Export-ModuleMember -Function Invoke-NativeCommand;
