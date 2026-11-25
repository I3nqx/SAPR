param(
    [Parameter(Mandatory = $true)] [string] $Source,
    [string] $Python = 'python',
    [string] $Altera = 'C:/altera/13.0sp1',
    [switch] $FastTraffic
)
$ErrorActionPreference = 'Stop'
$tool = Join-Path $Altera 'nios2eds/bin/gnu/H-i686-mingw32/bin'
$name = [IO.Path]::GetFileNameWithoutExtension($Source)
$defines = @()
if ($FastTraffic) {
    if ($name -ne 'traffic') { throw 'FastTraffic applies only to traffic.c' }
    $name = 'traffic_fast'
    $defines = @('-DPHASE_TICKS=16u')
}
New-Item -ItemType Directory -Force software_build | Out-Null
$prefix = "software_build/$name"

& "$tool/nios2-elf-gcc.exe" -O2 -ffreestanding -nostdlib -G0 -mno-hw-mul -mno-hw-div `
    @defines "-Wl,-T,$PSScriptRoot/memory.ld" -o "$prefix.elf" "$PSScriptRoot/start.S" $Source -lgcc
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& "$tool/nios2-elf-objcopy.exe" -O binary "$prefix.elf" "$prefix.bin"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& $Python "$PSScriptRoot/bin_to_hex.py" "$prefix.bin" "$prefix.hex" "$prefix.dat"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& "$tool/nios2-elf-objdump.exe" -d "$prefix.elf" | Set-Content -Encoding ascii "$prefix.lst"
