# https://github.com/PowerShell/Win32-OpenSSH/issues/2474
if ($env:OS -eq "Windows_NT" -and -not [string]::IsNullOrWhiteSpace($env:SSH_CLIENT)) {
  if ((Get-Command sshd.exe -CommandType Application).Version -eq "10.4.0.0") {
    $env:Path += ";" + [Environment]::GetEnvironmentVariable("Path", "User")
  }
}

$env:ALIAE_CONFIG = "https://raw.githubusercontent.com/harrhp/configuration/HEAD/files/aliae.yaml";
aliae init pwsh | Invoke-Expression
