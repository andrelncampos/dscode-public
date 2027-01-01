# Installs DsCode on Windows for the current user. No administrator right is needed.
#   irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
# Running it again updates the installation. To undo: dscode --uninstall
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

  $api = if ($env:DSCODE_RELEASE_API) { $env:DSCODE_RELEASE_API } else { 'https://api.github.com/repos/andrelncampos/dscode-public/releases/latest' }
  $target = if ($env:DSCODE_INSTALL_DIR) { $env:DSCODE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\dscode' }
  $temp = Join-Path ([IO.Path]::GetTempPath()) ('dscode-' + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $temp | Out-Null
  try {
    $release = Invoke-RestMethod -Uri $api -UseBasicParsing
    $package = $release.assets | Where-Object { $_.name -like 'dscode-v*-windows-x64.zip' } | Select-Object -First 1
    $checksums = $release.assets | Where-Object { $_.name -eq 'checksums.txt' } | Select-Object -First 1
    if (-not $package -or -not $checksums) { throw 'The latest release has no Windows package.' }

    Write-Host "Downloading $($package.name)..."
    $zip = Join-Path $temp $package.name
    $list = Join-Path $temp 'checksums.txt'
    Invoke-WebRequest -Uri $package.browser_download_url -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri $checksums.browser_download_url -OutFile $list -UseBasicParsing
    $digest = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ((Get-Content -LiteralPath $list) -notcontains "$digest  $($package.name)") {
      throw 'The download does not match the published checksum. Nothing was installed.'
    }

    $files = Join-Path $temp 'files'
    Expand-Archive -LiteralPath $zip -DestinationPath $files -Force
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    # The program first: while it is running Windows refuses, and nothing else was changed yet.
    $program = @('dscode.exe', 'node.exe') | ForEach-Object { Join-Path $files $_ } | Where-Object { Test-Path -LiteralPath $_ }
    try { $program | ForEach-Object { Copy-Item -LiteralPath $_ -Destination $target -Force } }
    catch { throw "Close every DsCode window and run this again. ($($_.Exception.Message))" }
    Get-ChildItem -LiteralPath $files -Force | Copy-Item -Destination $target -Recurse -Force

    $command = @('dscode.exe', 'dscode.cmd') | ForEach-Object { Join-Path $target $_ } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $command) { throw 'The package has no dscode program.' }
    Write-Host "$(& $command --version | Select-Object -First 1) is in $target"
    & $command --install
  }
  finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
  }
}
