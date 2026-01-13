param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("Start","SaveState","PowerOff","ACPIOff")]
    [string]$Action,

    [Parameter(Mandatory = $false)]
    [string[]]$VMNames,

    [Parameter(Mandatory = $false)]
    [ValidateSet("gui","headless","separate")]
    [string]$StartType = "headless"
)

function Require-VBoxManage {
    $cmd = Get-Command VBoxManage.exe -ErrorAction SilentlyContinue
    if (-not $cmd) {
        Write-Error "No s'ha trobat VBoxManage.exe. Comprova que VirtualBox estigui instal·lat i que VBoxManage estigui al PATH."
        exit 1
    }
}

function Ask-VMNames {
    $raw = Read-Host "Introdueix els noms de les VM separats per comes (ex: VM1,VM2)"
    return ($raw -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
}

function Ask-Action {
    Write-Host ""
    Write-Host "Accions disponibles:"
    Write-Host "1. Encendre (Start)"
    Write-Host "2. Desar estat (SaveState)"
    Write-Host "3. Aturar forçat (PowerOff)"
    Write-Host "4. Aturar amb ACPI (ACPIOff)"
    $opt = Read-Host "Tria una opció (1-4)"
    switch ($opt) {
        "1" { return "Start" }
        "2" { return "SaveState" }
        "3" { return "PowerOff" }
        "4" { return "ACPIOff" }
        default {
            Write-Host "Opció no vàlida."
            return $null
        }
    }
}

Require-VBoxManage

if (-not $VMNames -or $VMNames.Count -eq 0) {
    $VMNames = Ask-VMNames
}

if (-not $Action) {
    $Action = Ask-Action
    if (-not $Action) { exit 1 }
}

foreach ($vm in $VMNames) {
    if ($Action -eq "Start") {
        VBoxManage startvm "$vm" --type $StartType | Out-Null
        Write-Host "Encenent: $vm ($StartType)"
    }
    elseif ($Action -eq "SaveState") {
        VBoxManage controlvm "$vm" savestate | Out-Null
        Write-Host "Desant estat: $vm"
    }
    elseif ($Action -eq "PowerOff") {
        VBoxManage controlvm "$vm" poweroff | Out-Null
        Write-Host "Aturant (forçat): $vm"
    }
    elseif ($Action -eq "ACPIOff") {
        VBoxManage controlvm "$vm" acpipowerbutton | Out-Null
        Write-Host "Enviant ACPI power button: $vm"
    }
}

Write-Host "Acció completada: $Action"
