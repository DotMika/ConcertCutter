[CmdletBinding()]
param([string] $CompilerPath)
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    if (-not $CompilerPath) {
        $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
        if ($command) { $CompilerPath = $command.Source }
        foreach ($base in @(${env:ProgramFiles(x86)}, $env:ProgramFiles)) {
            if ($CompilerPath) { break }
            if (-not $base) { continue }
            $candidate = Join-Path $base 'Inno Setup 6\ISCC.exe'
            if (Test-Path -LiteralPath $candidate) { $CompilerPath = $candidate }
        }
    }
    if (-not $CompilerPath -or -not (Test-Path -LiteralPath $CompilerPath -PathType Leaf)) {
        throw 'Install Inno Setup 6.3+ or specify -CompilerPath.'
    }
    $version = python -c "import concertcutter; print(concertcutter.__version__)"
    if ($LASTEXITCODE -ne 0 -or $version -notmatch '^\d+\.\d+\.\d+$') {
        throw 'Cannot determine a stable ConcertCutter version.'
    }
    $exe = Get-Item -LiteralPath 'dist\ConcertCutter.exe'
    $reader = [System.IO.BinaryReader]::new($exe.OpenRead())
    try {
        $magic = $reader.ReadUInt16()
        $reader.BaseStream.Position = 0x3c
        $reader.BaseStream.Position = $reader.ReadUInt32()
        if ($magic -ne 0x5a4d -or $reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664) {
            throw 'The input must be a Windows x64 ConcertCutter.exe.'
        }
    } finally { $reader.Dispose() }
    $before = (Get-FileHash -LiteralPath $exe.FullName -Algorithm SHA256).Hash
    & $CompilerPath "/DBuildVersion=$version" 'windows\ConcertCutter.iss'
    if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE." }
    $after = (Get-FileHash -LiteralPath $exe.FullName -Algorithm SHA256).Hash
    if ($before -ne $after) { throw 'The installer build changed the portable executable.' }
    $installer = Get-Item -LiteralPath 'dist\ConcertCutter-Setup.exe'
    $hash = (Get-FileHash -LiteralPath $installer.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  ConcertCutter-Setup.exe" | Set-Content -LiteralPath 'dist\SHA256SUMS-Setup.txt' -Encoding ascii
} finally {
    Pop-Location
}
