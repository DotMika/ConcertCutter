# Run on a clean Windows x64 test machine: this installs and uninstalls ConcertCutter.
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $setup = (Get-Item -LiteralPath 'dist\ConcertCutter-Setup.exe').FullName
    $portable = (Get-Item -LiteralPath 'dist\ConcertCutter.exe').FullName
    $programs = [System.Environment]::GetFolderPath('Programs')
    $shortcut = Join-Path $programs 'ConcertCutter.lnk'
    $entry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{1f41e07e-270c-4c5a-8f31-bd99bd1f623c}_is1'
    if ((Test-Path -LiteralPath $entry) -or (Test-Path -LiteralPath $shortcut)) {
        throw 'Use a clean Windows test machine; ConcertCutter appears installed already.'
    }
    $target = Join-Path $env:TEMP ('ConcertCutter setup probe ' + [guid]::NewGuid().ToString('N'))
    $logBase = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { $env:TEMP }
    $log = Join-Path $logBase 'ConcertCutter-Setup-CI.log'
    $installArgs = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /NOCLOSEAPPLICATIONS /DIR="{0}" /LOG="{1}"' -f $target, $log
    $installed = Join-Path $target 'ConcertCutter.exe'
    $marker = Join-Path $target '.concertcutter-installed'
    $uninstaller = Join-Path $target 'unins000.exe'
    $expected = (Get-FileHash -LiteralPath $portable -Algorithm SHA256).Hash

    # A second installation exercises reuse of the same installed location/entry.
    foreach ($attempt in (1, 2)) {
        $p = Start-Process -FilePath $setup -ArgumentList $installArgs -Wait -PassThru
        if ($p.ExitCode -ne 0) { throw "Setup run $attempt exited $($p.ExitCode); see $log." }
        $actual = (Get-FileHash -LiteralPath $installed -Algorithm SHA256).Hash
        if ($actual -ne $expected) { throw 'Installed EXE differs from the portable EXE.' }
        foreach ($path in @($marker, $shortcut, $uninstaller, $entry)) {
            if (-not (Test-Path -LiteralPath $path)) { throw "Missing installed item: $path" }
        }
        $shell = New-Object -ComObject 'WScript.Shell'
        if ($shell.CreateShortcut($shortcut).TargetPath -ne $installed) {
            throw 'The Start menu shortcut does not launch the installed copy.'
        }
    }

    $keep = Join-Path $target 'user-created-file.txt'
    'must survive uninstall' | Set-Content -LiteralPath $keep
    $p = Start-Process -FilePath $uninstaller -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "Uninstaller exited $($p.ExitCode)." }
    foreach ($path in @($installed, $marker, $shortcut, $entry)) {
        if (Test-Path -LiteralPath $path) { throw "Uninstall left a tracked item: $path" }
    }
    if (-not (Test-Path -LiteralPath $keep)) { throw 'Uninstall deleted a user-created file.' }
    Remove-Item -LiteralPath $keep
    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
} finally {
    Pop-Location
}
