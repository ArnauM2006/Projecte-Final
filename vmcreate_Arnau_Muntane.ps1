param(
    [Parameter(Mandatory = $false)]
    [string]$VMName,

    [Parameter(Mandatory = $false)]
    [string]$BaseFolder,

    [Parameter(Mandatory = $false)]
    [string]$OSType = "Other_64",

    [Parameter(Mandatory = $false)]
    [int]$MemoryMB = 2048,

    [Parameter(Mandatory = $false)]
    [int]$VRAMMB = 16,

    [Parameter(Mandatory = $false)]
    [ValidateSet("nat","bridged","hostonly","intnet","none")]
    [string]$NicMode = "nat"
)

function Require-VBoxManage {
    $cmd = Get-Command VBoxManage.exe -ErrorAction SilentlyContinue
    if (-not $cmd) {
        Write-Error "No s'ha trobat VBoxManage.exe. Comprova que VirtualBox estigui instal·lat i que VBoxManage estigui al PATH."
        exit 1
    }
}

Require-VBoxManage

if (-not $VMName) {
    $VMName = Read-Host "Introdueix el nom de la nova màquina virtual"
}

if (-not $BaseFolder) {
    $BaseFolder = Read-Host "Introdueix la carpeta base on es guardaran les VM (per exemple: C:\VMs)"
}

if (-not (Test-Path -Path $BaseFolder)) {
    try {
        New-Item -ItemType Directory -Path $BaseFolder -Force | Out-Null
    } catch {
        Write-Error "No s'ha pogut crear la carpeta base: $BaseFolder"
        exit 1
    }
}

VBoxManage createvm --name "$VMName" --ostype "$OSType" --basefolder "$BaseFolder" --register | Out-Null

VBoxManage modifyvm "$VMName" --memory $MemoryMB --vram $VRAMMB --ioapic on --boot1 dvd --boot2 disk --boot3 none --boot4 none | Out-Null

for ($i = 1; $i -le 8; $i++) {
    VBoxManage modifyvm "$VMName" --("nic$i") $NicMode | Out-Null
    VBoxManage modifyvm "$VMName" --("cableconnected$i") on | Out-Null
}

Write-Host "VM creada correctament: $VMName"
Write-Host "Carpeta base: $BaseFolder"
Write-Host "Adaptadors de xarxa configurats (1..8) en mode: $NicMode"
Write-Host "Nota: aquesta VM es crea sense disc. Pots afegir un disc o fer la instal·lació manualment des de VirtualBox."
