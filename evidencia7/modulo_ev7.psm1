#funcion para desplegar eventos filtrados por tipo(Aplicacion, Sistema y Seguridad), fecha, Id y Mensaje. 
function eventos{
	Get-WinEvent -LogName Security, Application, System | Select-Object Id, TimeCreated, LogName, Message | 
	Tee-Object -FilePath "Eventos.csv" | Format-Table -AutoSize
	Set-StrictMode -Version Latest 
}


#funcion para desplegar procesos filtrados por Id, Proceso y Ruta de Acceso.
function procesos{
	Get-Process | Select-Object Id, ProcessName, Path | Tee-Object -FilePath "Procesos.csv" |Format-Table -AutoSize
	Set-StrictMode -Version Latest
}


#funcion para filtrar conexiones a internet
function conexiones{
	Get-NetTCPConnection -AppliedSetting Internet | Tee-Object -FilePath "Conexiones.csv" |	Format-Table -AutoSize	
	Set-StrictMode -Version Latest
}

#funcion para filtar ips
function ip{
	Get-NetTCPConnection -AppliedSetting Internet | Select-Object RemoteAddress, RemotePort, AppliedSetting | 
	Tee-Object -FilePath "ips.csv" | Format-Table -AutoSize
	Set-StrictMode -Version Latest	
}

#funcion para comprobar ip con ABUSEIPDB
function abusos {
    $key = "31164fdcb4df9c0b7c206e62deb48223f4266524101cca15063a1881e731c2d92262205b3d2c4c58"
    $resultados = @() 
    $ips = Get-NetTCPConnection | Select-Object -ExpandProperty RemoteAddress -Unique

    $headers = @{
        "Key"   = $key
        "Accept" = "application/json"
    }

    foreach ($ip in $ips) {
        if ([string]::IsNullOrWhiteSpace($ip) -or $ip -eq '::') { continue }

        try {
            $url = "https://api.abuseipdb.com/api/v2/check?ipAddress=$ip"
            $response = Invoke-RestMethod -Uri $url -Headers $headers -Method Get

            $resultados += [PSCustomObject]@{
                IP            = $ip
                AbuseScore    = $response.data.abuseConfidenceScore
                Reportes      = $response.data.totalReports
                Pais          = $response.data.countryCode
                Uso           = $response.data.usageType
                UltimoReporte = $response.data.lastReportedAt
            }
        }
        catch {
            Write-Output "Error al consultar $ip : $_"
        }
    }

    $resultados | Tee-Object -FilePath "Abusos.csv" | Format-Table -AutoSize
}