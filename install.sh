#!/usr/bin/env bash

set -e

log() {
  GREEN='\033[0;32m'
  NC='\033[0m'
  printf "%b%s%b\n" "$GREEN" "$1" "$NC"
}

install_gitconfig() {
  log "installing gitconfig"
  cp ./files/.gitconfig ~/
}

install_pwsh_profile() {
  log "installing pwsh profile"
  pwsh_profile=$(pwsh -NoProfile -Command '$PROFILE')
  pwsh_profile_dir=$(dirname $pwsh_profile)
  mkdir -p $pwsh_profile_dir
  ls -lA $pwsh_profile_dir


  feature_profile="$pwsh_profile_dir/devcontainer-feature.ps1"
  if [ -f /.dockerenv ] && [ -f $pwsh_profile ] && [ ! -f $feature_profile ]; then
    log "saved existing profile $feature_profile"
    mv $pwsh_profile $feature_profile
  fi

  cp ./files/Microsoft.PowerShell_profile.ps1 $pwsh_profile

  if [ -f $feature_profile ]; then
    log "add sourcing of existing profile"
    echo ". $feature_profile" >> $pwsh_profile
  fi
}

install_self_signed_ca() {
  log "installing ca"
  sudo cp ./files/root-ca.crt /usr/local/share/ca-certificates
  sudo update-ca-certificates
}

install() {
  install_gitconfig
  install_pwsh_profile
  install_self_signed_ca
}

install
