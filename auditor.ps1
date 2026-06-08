# Script de Auditoría Automatizada de Seguridad (Hardening Local)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
# Asignado a: Nina Calle Anthony Rafael
Clear-Host
Write-Host "Iniciando auditoría de seguridad local..." -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 1. Verificación del Firewall
$fw = Get-NetFirewallProfile
$fwActivo = $true

foreach ($perfil in $fw) {
    if ($perfil.Enabled -eq "False") {
        $fwActivo = $false
    }
}

if ($fwActivo -eq $false) {
    Write-Host "[FALLO] El Firewall del sistema está DESACTIVADO. (Riesgo Alto)" -ForegroundColor Red
} else {
    Write-Host "[BIEN] El Firewall del sistema está ACTIVADO en todos los perfiles." -ForegroundColor Green
}

# 2. Verificación de la cuenta "Invitado"
try {
    $invitado = Get-LocalUser | Where-Object { $_.SID -like "S-1-5-*-501" -or $_.Name -eq "Invitado" -or $_.Name -eq "Guest" }
    if ($invitado.Enabled) {
        Write-Host "[FALLO] La cuenta de 'Invitado' está ACTIVADA. (Riesgo Alto)" -ForegroundColor Yellow
    } else {
        Write-Host "[BIEN] La cuenta de 'Invitado' está correctamente deshabilitada." -ForegroundColor Green
    }
} catch {
    Write-Host "[ERROR] No se pudo verificar la cuenta de Invitado." -ForegroundColor DarkRed
}

# 3. Verificación de usuarios vulnerables o de "prueba"
$usuarios = Get-LocalUser
$usuarioPruebaEncontrado = $false

foreach ($user in $usuarios) {
    if ($user.Name -like "*prueba*" -or $user.Name -eq "admin" -or $user.Name -eq "user") {
        Write-Host "[FALLO] Se encontró un usuario llamado '$($user.Name)' potencialmente inseguro. (Riesgo Crítico)" -ForegroundColor Red
        $usuarioPruebaEncontrado = $true
    }
}

if (-not $usuarioPruebaEncontrado) {
    Write-Host "[BIEN] No se detectaron usuarios temporales o de 'prueba' activos." -ForegroundColor Green
}

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Auditoría finalizada." -ForegroundColor Cyan