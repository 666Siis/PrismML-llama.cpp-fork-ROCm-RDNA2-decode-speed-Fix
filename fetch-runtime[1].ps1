# Collect the two HIP runtime DLLs that this llama.cpp ROCm build needs, copying
# them out of an installed ROCm SDK (therock Python wheel or a full HIP SDK).
#
# The build's ggml-hip.dll imports `amdhip64_7.dll` and that DLL in turn
# dynamically loads `amd_comgr0702.dll` by exact name. Both live in the SDK's
# `_rocm_sdk_core\bin` (wheel) or `bin` (full SDK).
#
# Usage:
#   .\fetch-runtime.ps1 -SdkBin "E:\...\site-packages\_rocm_sdk_core\bin"
#   .\fetch-runtime.ps1                       # auto-detect
#   .\fetch-runtime.ps1 -SearchRoots "D:\ROCm" "E:\envs"

param(
    [string]$SdkBin,
    [string]$OutDir = (Join-Path (Split-Path $PSScriptRoot -Parent) 'runtime'),
    [string[]]$SearchRoots = @(),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

function Test-SdkBin {
    param([string]$Path)
    return ($Path -and (Test-Path -LiteralPath (Join-Path $Path 'amdhip64_7.dll')))
}

function Find-PythonSdkBin {
    foreach ($exe in @('python', 'python3', 'py')) {
        $cmd = Get-Command $exe -ErrorAction SilentlyContinue
        if (-not $cmd) { continue }
        try {
            $argList = if ($exe -eq 'py') { @('-3', '-c', 'import _rocm_sdk_core,os;print(os.path.join(os.path.dirname(_rocm_sdk_core.__file__),"bin"))') } else { @('-c', 'import _rocm_sdk_core,os;print(os.path.join(os.path.dirname(_rocm_sdk_core.__file__),"bin"))') }
            $out = & $cmd.Source @argList 2>$null
            if ($LASTEXITCODE -eq 0 -and $out -and (Test-SdkBin $out.Trim())) { return $out.Trim() }
        } catch { }
    }
    return $null
}

function Find-SdkBin {
    if ($SdkBin) {
        if (Test-SdkBin $SdkBin) { return $SdkBin }
        throw "amdhip64_7.dll not found in -SdkBin '$SdkBin'"
    }

    $candidates = @()
    if ($env:HIP_PATH)  { $candidates += (Join-Path $env:HIP_PATH 'bin') }
    if ($env:ROCM_PATH) { $candidates += (Join-Path $env:ROCM_PATH 'bin') }
    if (Test-Path 'C:\Program Files\AMD\ROCm') {
        $candidates += (Get-ChildItem 'C:\Program Files\AMD\ROCm' -Directory |
            ForEach-Object { Join-Path $_.FullName 'bin' })
    }
    foreach ($c in $candidates) {
        if (Test-SdkBin $c) { return $c }
    }

    $py = Find-PythonSdkBin
    if ($py) { return $py }

    foreach ($root in $SearchRoots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        $hit = Get-ChildItem -LiteralPath $root -Filter 'amdhip64_7.dll' -Recurse -File -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($hit) { return $hit.DirectoryName }
    }

    throw @"
Could not locate amdhip64_7.dll automatically.

Point -SdkBin at the directory that contains amdhip64_7.dll, usually:
  ...\Lib\site-packages\_rocm_sdk_core\bin
or, for a full HIP SDK:
  C:\Program Files\AMD\ROCm\<version>\bin
"@
}

$bin = Find-SdkBin
Write-Host "ROCm SDK bin: $bin"

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$wanted = @('amdhip64_7.dll', 'amd_comgr0702.dll')
foreach ($name in $wanted) {
    $src = Join-Path $bin $name
    if (-not (Test-Path -LiteralPath $src)) {
        # tolerate a different comgr soname in another SDK version
        if ($name -like 'amd_comgr*') {
            $alt = Get-ChildItem -LiteralPath $bin -Filter 'amd_comgr*.dll' -File -ErrorAction SilentlyContinue |
                Sort-Object Length -Descending | Select-Object -First 1
            if ($alt) { $src = $alt.FullName; Write-Host "using $($alt.Name) as comgr" }
        }
    }
    if (-not (Test-Path -LiteralPath $src)) { throw "missing $name in $bin" }

    $dst = Join-Path $OutDir $name
    if ((Test-Path -LiteralPath $dst) -and -not $Force) {
        Write-Host "exists, keeping: $name"
    } else {
        Copy-Item -LiteralPath $src -Destination $dst -Force
        Write-Host ("copied: {0} -> {1} ({2:N1} MB)" -f (Split-Path $src -Leaf), $dst, ((Get-Item $dst).Length / 1MB))
    }
}

Write-Host ''
Write-Host 'Next:'
Write-Host '  .\install.ps1 -Target <your build directory>'
