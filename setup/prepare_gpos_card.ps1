# prepare_gpos_card.ps1 -- the LightSpeed Studio card tool (prepare_full_card.ps1), generalized for any PC.
# MBR, FAT32 boot volume (slot 0) = the whole card from 1 MiB to 8 MiB before the end (size read from the card itself, no fixed size),
# and the 8 MiB journal partition type 0xDA (slot 1) at the very END of the card. Then it copies BOOT.BIN from the release image,
# zero-fills the journal partition (a new, empty journal) and verifies both.
#
# Same method as the original: diskpart does the clean, the partitions, the FAT32 format (quick, 4 KiB clusters, label GPOS), the
# active flag and the letter. NOTE: Windows has long refused FAT32 volumes over 32 GB; recent Windows 11 builds raised the command-line limit to
# 2 TB. If diskpart's format refuses on this PC, the output will say so and the script stops before writing anything else.
#
#   .\prepare_gpos_card.ps1 -DiskNumber N -ExpectedSerial <serial> -ExpectedSize <bytes> -Image <BIN>            (DRY RUN: changes nothing)
#   .\prepare_gpos_card.ps1 ... -Execute -ConfirmErase <serial>                                                  (elevated PowerShell)
#
# EDIT for your PC: -DiskNumber, -ExpectedSerial and -ExpectedSize come from:  Get-Disk | Select Number,FriendlyName,SerialNumber,Size
#                   -Image is the path to GPOS_v2.1_PZ7020_BOOT.BIN
#
# THIS ERASES THE TARGET DISK. Safety: dry run by default; the target must be USB, not disk 0, not a boot/system disk, 512-byte
# sectors, large enough, and its serial and size must equal what you pass. Some card readers report the same serial for every card,
# so the dry run also prints the disk's current partitions and files so you can see what will be erased. -Execute needs -ConfirmErase
# equal to the serial.
param(
  [Parameter(Mandatory = $true)][int]$DiskNumber,
  [Parameter(Mandatory = $true)][string]$ExpectedSerial,
  [Parameter(Mandatory = $true)][long]$ExpectedSize,
  [Parameter(Mandatory = $true)][string]$Image,
  [string]$ImageSha256 = 'eec6b35b858d11e6d995f2e4c2aacfcf78c673625997a7eb1cab1fb684472281',   # GPOS v2.1 release image
  [string]$ConfirmErase = '',
  [switch]$Execute
)
$ErrorActionPreference = 'Stop'
function Fail([string]$m) { throw "REFUSED: $m" }
$JournalSectors = 16384L                          # 8 MiB journal partition, unchanged from the original
$s0 = 2048L                                       # boot volume starts at 1 MiB, unchanged from the original
$needSectors = 2097152L                           # 1 GiB sanity floor: FAT32 needs at least 65525 clusters (about 256 MiB with 4 KiB clusters)
function Sha([byte[]]$b) { [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($b)).Replace('-', '') }

$d = Get-Disk -Number $DiskNumber -ErrorAction Stop
$serial = ([string]$d.SerialNumber).Trim()
if ($d.BusType -ne 'USB')                          { Fail "disk $DiskNumber bus type is '$($d.BusType)', not USB" }
if ($d.Number -eq 0 -or $d.IsBoot -or $d.IsSystem) { Fail "disk $DiskNumber is a boot/system disk" }
if ($serial -ne $ExpectedSerial.Trim())            { Fail "serial '$serial' != expected '$ExpectedSerial'" }
if ([long]$d.Size -ne $ExpectedSize)               { Fail "size $($d.Size) != expected $ExpectedSize" }
if ($d.LogicalSectorSize -ne 512)                  { Fail "logical sector size $($d.LogicalSectorSize) != 512" }
if ($d.IsReadOnly)                                 { Fail "disk is read-only (check the card's lock switch)" }
$deviceSectors = [long]($d.Size / 512)
if ($deviceSectors -lt $needSectors)               { Fail "card has $deviceSectors sectors, needs at least $needSectors" }
# geometry comes from the card itself: the journal is the LAST 16384 sectors, the boot volume is everything between 1 MiB and the journal
$s1 = [long]([math]::Floor(($deviceSectors - $JournalSectors) / 2) * 2)     # even, so the diskpart offset in KB is whole
$sizeMB0 = [long][math]::Floor(($s1 - $s0) * 512 / 1MB)
$FatSectors = $sizeMB0 * 2048L
# the release image is the only thing written to the card, so it must be intact BEFORE anything is erased
if (-not (Test-Path -LiteralPath $Image)) { Fail "image not found: $Image" }
$imgHash = (Get-FileHash -LiteralPath $Image -Algorithm SHA256).Hash
if ($ImageSha256 -and $imgHash -ne $ImageSha256.ToUpper()) { Fail "image sha256 $imgHash does not match the release; download it again" }
$jb = New-Object byte[] ($JournalSectors * 512)   # a new, empty journal
$JournalSha256 = Sha $jb
$existing = @(Get-Partition -DiskNumber $DiskNumber -ErrorAction SilentlyContinue)

$offKB0 = $s0 * 512 / 1024; $sizeMB0 = $FatSectors * 512 / 1MB
$offKB1 = $s1 * 512 / 1024; $sizeMB1 = $JournalSectors * 512 / 1MB
$dp = @"
select disk $DiskNumber
clean
convert mbr
create partition primary offset=$offKB0 size=$sizeMB0
set id=0C override
active
format fs=fat32 quick unit=4096 label=GPOS
assign
create partition primary offset=$offKB1 size=$sizeMB1
set id=DA override
exit
"@

"TARGET DISK    : Number $DiskNumber '$($d.FriendlyName)' serial $serial USB $($d.Size) bytes ($deviceSectors sectors) style $($d.PartitionStyle)"
"WILL BE ERASED : $($existing.Count) existing partition(s) on this disk"
foreach ($ep in $existing) { "  existing partition $($ep.PartitionNumber): type $($ep.Type) offset $($ep.Offset) size $([math]::Round($ep.Size/1MB)) MB letter $($ep.DriveLetter)"; if ($ep.DriveLetter) { $its = @(Get-ChildItem -LiteralPath ("{0}:\" -f $ep.DriveLetter) -Force -ErrorAction SilentlyContinue); "    files: " + $(if ($its.Count) { ($its.Name -join ", ") } else { "(none)" }) } }
"PLANNED LAYOUT : slot 0 FAT32 0x0C active start_lba=$s0 sectors=$FatSectors ($([math]::Round($FatSectors*512/1GB,2)) GiB = the whole card but the journal, 4 KiB clusters, label GPOS)"
"                 slot 1 type 0xDA start_lba=$s1 sectors=$JournalSectors (8 MiB journal, the very end of the card) end=$($s1 + $JournalSectors) <= $deviceSectors"
"BOOT.BIN       : $Image  sha256 $($imgHash.ToLower()) (matches the release)"
"JOURNAL        : new, empty (zero-filled)"
"DISKPART SCRIPT:"; $dp
if (-not $Execute) { "DRY RUN: nothing was changed. Re-run with -Execute -ConfirmErase $serial from an elevated PowerShell."; return }

$id = [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { Fail "run from an elevated (Administrator) PowerShell" }
if ($ConfirmErase.Trim() -ne $serial) { Fail "-ConfirmErase must equal the serial '$serial' to erase this disk" }

$tmp = Join-Path $env:TEMP ("fresh_card_{0}.txt" -f ([guid]::NewGuid().ToString('N')))
Set-Content -LiteralPath $tmp -Value $dp -Encoding ASCII
try { & diskpart /s $tmp; if ($LASTEXITCODE -ne 0) { Fail "diskpart exit $LASTEXITCODE" } } finally { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 4

# verify the MBR bytes directly
$fs = New-Object System.IO.FileStream("\\.\PhysicalDrive$DiskNumber", [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
$mbr = New-Object byte[] 512; [void]$fs.Read($mbr, 0, 512); $fs.Close()
if ($mbr[510] -ne 0x55 -or $mbr[511] -ne 0xAA) { Fail "MBR signature missing" }
function Slot([int]$i) { $o = 446 + 16 * $i; @{ type = $mbr[$o+4]; start = [BitConverter]::ToUInt32($mbr, $o+8); sectors = [BitConverter]::ToUInt32($mbr, $o+12) } }
$a = Slot 0; $b = Slot 1
"MBR slot 0: type=0x{0:X2} start_lba={1} sectors={2}" -f $a.type, $a.start, $a.sectors
"MBR slot 1: type=0x{0:X2} start_lba={1} sectors={2}" -f $b.type, $b.start, $b.sectors
if ($a.type -ne 0x0C -or $a.start -ne $s0 -or $a.sectors -ne $FatSectors) { Fail "slot 0 is not as planned" }
if ($b.type -ne 0xDA -or $b.start -ne $s1 -or $b.sectors -ne $JournalSectors) { Fail "slot 1 is not as planned" }
if ((Slot 2).type -ne 0 -or (Slot 3).type -ne 0) { Fail "unexpected extra partitions" }

# find the new boot volume's drive letter
$letter = $null
for ($i = 0; $i -lt 20 -and -not $letter; $i++) {
  $p = Get-Partition -DiskNumber $DiskNumber | Where-Object { $_.MbrType -eq 12 -and $_.DriveLetter } | Select-Object -First 1
  if ($p) { $letter = $p.DriveLetter } else { Start-Sleep -Seconds 1 }
}
if (-not $letter) { Fail "the new FAT32 volume got no drive letter" }
$vol = Get-Volume -DriveLetter $letter
if ($vol.FileSystem -ne 'FAT32') { Fail "new volume is $($vol.FileSystem)" }

if ($vol.Size -lt ($FatSectors * 512 * 0.95)) { Fail "the new volume is only $($vol.Size) bytes; expected about $($FatSectors * 512)" }
Copy-Item -LiteralPath $Image -Destination "${letter}:\BOOT.BIN" -Force
Write-VolumeCache -DriveLetter $letter -ErrorAction SilentlyContinue
if ((Get-FileHash -LiteralPath "${letter}:\BOOT.BIN" -Algorithm SHA256).Hash -ne $imgHash) { Fail "BOOT.BIN read-back differs from the image" }
# the journal partition has no volume, so a raw write into it is allowed
function Open-Raw([bool]$w) { $a = if ($w) { [IO.FileAccess]::ReadWrite } else { [IO.FileAccess]::Read }; New-Object System.IO.FileStream("\\.\PhysicalDrive$DiskNumber", [System.IO.FileMode]::Open, $a, [System.IO.FileShare]::ReadWrite) }
function Read-Journal { $f = Open-Raw $false; try { [void]$f.Seek($s1 * 512, 'Begin'); $b = New-Object byte[] ($JournalSectors * 512); $g = 0; while ($g -lt $b.Length) { $r = $f.Read($b, $g, $b.Length - $g); if ($r -le 0) { break }; $g += $r }; if ($g -ne $b.Length) { Fail "short journal read" }; , $b } finally { $f.Close() } }
function Write-Journal { $f = Open-Raw $true; try { [void]$f.Seek($s1 * 512, 'Begin'); $f.Write($jb, 0, $jb.Length); $f.Flush() } finally { $f.Close() } }
Write-Journal
if ((Sha (Read-Journal)) -ne $JournalSha256) { Fail "the journal does not read back identical after writing it" }
Write-VolumeCache -DriveLetter $letter -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
if ((Sha (Read-Journal)) -ne $JournalSha256) { "journal changed after the write; writing it again"; Write-Journal; if ((Sha (Read-Journal)) -ne $JournalSha256) { Fail "the journal does not stay identical" } }
$sizeGiB = [math]::Round($vol.Size / 1GB, 2)
"DONE: card ready on ${letter}: $sizeGiB GiB FAT32 of a $([math]::Round($d.Size/1GB,2)) GiB card; BOOT.BIN verified against the release; empty 8 MiB journal at the end of the card verified."
"NEXT: eject, put the card in the board, set the boot jumpers to SD, open the serial port at 115200 8-N-1, power on."
