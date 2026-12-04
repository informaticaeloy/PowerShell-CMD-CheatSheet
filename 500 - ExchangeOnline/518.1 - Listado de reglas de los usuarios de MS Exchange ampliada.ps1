# Instala el módulo oficial de Exchange Online solo para el usuario actual (no requiere permisos de administrador)
Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser

# Carga el módulo en la sesión actual de PowerShell para habilitar sus comandos
Import-Module ExchangeOnlineManagement

# Inicia sesión de forma interactiva en Exchange Online (abrirá una ventana de autenticación de Microsoft 365)
Connect-ExchangeOnline

# Obtiene TODAS las reglas de bandeja de entrada (incluyendo las ocultas) de un buzón específico y las muestra en formato de lista detallada
Get-InboxRule -Mailbox "usuario@contoso.com" -IncludeHidden | Format-List

# Lista las reglas (incluidas las ocultas) mostrando solo su prioridad, nombre y si están activas, ajustando el ancho de las columnas automáticamente
Get-InboxRule -Mailbox "usuario@contoso.com" -IncludeHidden | Select-Object Priority,Name,Enabled | Format-Table -AutoSize

# Filtra las reglas visibles para mostrar únicamente aquellas cuya prioridad sea mayor o igual a 3, detallando su prioridad, nombre y descripción
Get-InboxRule -Mailbox "usuario@contoso.com" | Where-Object { $_.Priority -ge 3 } | Format-List Priority,Name,Description

# Muestra todas las reglas visibles enfocándose en acciones de reenvío o redirección (ideal para auditar fugas de correo)
Get-InboxRule -Mailbox "usuario@contoso.com" | Format-List Priority,Name,ForwardTo,RedirectTo,ForwardAsAttachmentTo

# Busca el destinatario llamado "Expediciones" (buzón, grupo, contacto, etc.) y muestra su nombre, tipo de objeto y dirección de correo principal
Get-Recipient -Identity "Expediciones" | Format-List Name,RecipientType,PrimarySmtpAddress

# Cierra la sesión remota con Exchange Online sin pedir confirmación (buena práctica para liberar recursos)
Disconnect-ExchangeOnline -Confirm:$false
