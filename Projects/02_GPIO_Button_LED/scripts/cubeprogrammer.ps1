[CmdletBinding(DefaultParameterSetName = 'Program')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Program')]
    [ValidateNotNullOrEmpty()]
    [string] $Firmware,

    [Parameter(Mandatory, ParameterSetName = 'Connect')]
    [switch] $ConnectOnly,

    [ValidatePattern('^(SWD|COM[1-9][0-9]*)$')]
    [string] $Port = 'SWD',

    [ValidateRange(1200, 1000000)]
    [int] $BaudRate = 115200,

    [string] $ProbeSerial
)

$ErrorActionPreference = 'Stop'

if (-not $ConnectOnly) {
    $image = Get-Item -LiteralPath $Firmware
    if ($image.PSIsContainer -or $image.Extension -notin '.elf', '.hex') {
        throw 'Specify an ELF or Intel HEX file with embedded Flash addresses.'
    }
}

$programmer = Get-Command STM32_Programmer_CLI -CommandType Application -ErrorAction SilentlyContinue
if (-not $programmer) {
    throw 'Add the STM32CubeProgrammer bin directory to PATH, then reopen VS Code.'
}

$cliArgs = @('-c', "port=$Port")
if ($Port -eq 'SWD') {
    $cliArgs += 'mode=HOTPLUG', 'reset=SWrst', 'freq=1000'
    if ($ProbeSerial) {
        $cliArgs += "sn=$ProbeSerial"
    }
} else {
    if ($ProbeSerial) {
        throw '-ProbeSerial applies to SWD connections only.'
    }
    $cliArgs += "br=$BaudRate", 'P=EVEN'
}

if (-not $ConnectOnly) {
    $cliArgs += '-w', $image.FullName, '-v'
    if ($Port -eq 'SWD') {
        $cliArgs += '-rst'
    }
}

& $programmer.Source @cliArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
