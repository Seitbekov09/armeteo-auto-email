# send_email.ps1
# Mail.ru SMTP аркылы email жiберу

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ResultFile = Join-Path $ScriptDir "send_result.txt"
$TelegramFile = Join-Path $ScriptDir "telegram_temp.txt"
$ConfigFile = Join-Path $ScriptDir "config.ini"

function Read-IniValue($file, $section, $key) {
    $content = Get-Content $file -Encoding UTF8
    $inSection = $false
    foreach ($line in $content) {
        if ($line -match "^\[$section\]") { $inSection = $true; continue }
        if ($line -match "^\[" -and $inSection) { break }
        if ($inSection -and $line -match "^$key\s*=\s*(.+)$") {
            return $matches[1].Trim()
        }
    }
    return ""
}

try {
    # Config оку
    $fromEmail = Read-IniValue $ConfigFile "Email" "FROM_EMAIL"
    $password  = Read-IniValue $ConfigFile "Email" "PASSWORD"
    $toEmail   = Read-IniValue $ConfigFile "Email" "TO_EMAIL"
    $subject   = Read-IniValue $ConfigFile "Email" "SUBJECT"

    if (-not $fromEmail -or $fromEmail -eq "сіздің_email@mail.ru") {
        throw "config.ini файлында email мекенжайын толтырыңыз!"
    }

    # Телеграм мәтінін оку
    if (-not (Test-Path $TelegramFile)) {
        throw "telegram_temp.txt файлы табылмады!"
    }
    $body = Get-Content $TelegramFile -Encoding UTF8 -Raw

    # Mail.ru SMTP параметрлері
    $smtpServer = "smtp.mail.ru"
    $smtpPort   = 587

    $cred = New-Object System.Net.NetworkCredential($fromEmail, $password)

    $mail = New-Object System.Net.Mail.MailMessage
    $mail.From = $fromEmail
    $mail.To.Add($toEmail)
    $mail.Subject = "$subject - $(Get-Date -Format 'dd.MM.yyyy HH:mm')"
    $mail.Body = $body
    $mail.BodyEncoding = [System.Text.Encoding]::UTF8
    $mail.SubjectEncoding = [System.Text.Encoding]::UTF8

    $smtp = New-Object System.Net.Mail.SmtpClient($smtpServer, $smtpPort)
    $smtp.EnableSsl = $true
    $smtp.Credentials = $cred
    $smtp.Timeout = 30000

    $smtp.Send($mail)
    $smtp.Dispose()
    $mail.Dispose()

    Set-Content -Path $ResultFile -Value "OK" -Encoding UTF8
}
catch {
    $errMsg = $_.Exception.Message
    Set-Content -Path $ResultFile -Value "ERROR: $errMsg" -Encoding UTF8
}
