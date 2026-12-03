Connect-MgGraph -Scopes "User.Read.All","UserAuthenticationMethod.Read.All","AuditLog.Read.All"

$detalles = Get-MgReportAuthenticationMethodUserRegistrationDetail -All
$resultados = @()
$base = "https://graph.microsoft.com"

$total = $detalles.Count
$actual = 0

foreach ($u in $detalles) {

    $actual++
    $porcentaje = [math]::Round(($actual / $total) * 100, 1)
    Write-Progress -Activity "Auditando estado de MFA..." -Status "$actual de $total ($porcentaje%) - $($u.UserPrincipalName)" -PercentComplete $porcentaje

    # Saltar invitados para ir mucho mas rapido
    if ($u.UserType -eq "Guest" -or $u.UserPrincipalName -match "#EXT#") { continue }

    $ruta = "/beta/users/" + $u.Id + "/authentication/requirements"
    $req = Invoke-MgGraphRequest -Method GET -Uri ($base + $ruta)
    
    $resultados += [PSCustomObject]@{
        Nombre             = $u.UserDisplayName
        UPN                = $u.UserPrincipalName
        TipoUsuario        = if ($u.UserType -eq "Guest" -or $u.UserPrincipalName -match "#EXT#") { "Invitado" } else { "Miembro" }
        EstadoPerUserMFA   = $req.perUserMfaState
        MfaRegistrado      = $u.IsMfaRegistered
        MfaCapable         = $u.IsMfaCapable
        MetodosRegistrados = ($u.MethodsRegistered -join ", ")
    }
}

Write-Progress -Activity "Auditando estado de MFA..." -Completed
$resultados | Export-Csv -Path "C:\Temp\Informe_Completo_MFA.csv" -NoTypeInformation -Encoding UTF8 -Delimiter ";"
Write-Host "Exportacion completada en C:\Temp\Informe_Completo_MFA.csv" -ForegroundColor Green
