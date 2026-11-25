param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('mirror', 'traffic', 'apb_demo')]
    [string] $Program,
    [string] $Altera = 'C:/altera/13.0sp1',
    [string] $Python = 'python'
)

$ErrorActionPreference = 'Stop'
$lab = $PSScriptRoot
if ($Program -eq 'apb_demo') {
    $lab = Join-Path $PSScriptRoot '../lr4'
}

Push-Location $lab
try {
    $qsys = Join-Path $Altera 'quartus/sopc_builder/bin/qsys-generate.exe'
    & $qsys nios_system.qsys --synthesis=VERILOG --simulation=VERILOG '--search-path=./*,$'
    if ($LASTEXITCODE) { throw 'Qsys generation failed' }

    & "$PSScriptRoot/software/build.ps1" -Source "software/$Program.c" -Altera $Altera -Python $Python
    if ($LASTEXITCODE) { throw 'Nios II software build failed' }

    Copy-Item "software_build/$Program.hex" 'nios_system/synthesis/submodules/nios_system_memory.hex'
    & "$Altera/quartus/bin/quartus_sh.exe" --flow compile de1
    if ($LASTEXITCODE) { throw 'Quartus compilation failed' }
    Copy-Item 'output_files/de1.sof' "output_files/$Program.sof"
} finally {
    Pop-Location
}
