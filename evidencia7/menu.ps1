Set-StrictMode -Version Latest

function Mostrar-Menu {
    Write-Host "1. Exportar eventos"
    Write-Host "2. Exportar procesos"
    Write-Host "3. Exportar conexiones"
    Write-Host "4. Exportar IPs"
    Write-Host "5. Verificar IPs en AbuseIPDB"
    Write-Host "6. Salir"
}

do {
    Mostrar-Menu
    $opcion = Read-Host "Seleccione una opción"

    switch ($opcion) {
        "1" { eventos }
        "2" { procesos }
        "3" { conexiones }
        "4" { ip }
        "5" { abusos }
        "6" { Write-Host "Saliendo..."; break }
        default { Write-Host "Opción no válida, intente de nuevo." }
    }

    if ($opcion -ne "6") {
        Pause
    }

} while ($opcion -ne "6")
