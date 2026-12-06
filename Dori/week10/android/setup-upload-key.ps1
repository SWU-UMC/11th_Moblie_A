$ErrorActionPreference = 'Stop'
$keytool = 'C:/Program Files/Android/Android Studio1/jbr/bin/keytool.exe'
if (!(Test-Path -LiteralPath $keytool)) { throw 'Set $keytool to the JDK keytool.exe path from flutter doctor -v.' }
$props = Join-Path $PSScriptRoot 'key.properties'
$store = Join-Path $PSScriptRoot 'upload-keystore.jks'
if ((Test-Path -LiteralPath $props) -or (Test-Path -LiteralPath $store)) {
    throw 'A signing file already exists. Configure the existing keystore using key.properties.example.'
}
$password = Read-Host 'Upload keystore password (at least 6 characters)' -AsSecureString
$confirmation = Read-Host 'Confirm upload keystore password' -AsSecureString
$plain = [Net.NetworkCredential]::new('', $password).Password
$confirm = [Net.NetworkCredential]::new('', $confirmation).Password
try {
    if ($plain.Length -lt 6 -or $plain -cne $confirm) { throw 'Passwords must match and have at least 6 characters.' }
    $env:MOVIELOG_SETUP_KEY_PASSWORD = $plain
    & $keytool -genkeypair -storetype PKCS12 -keystore $store -alias upload -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=MovieLog Upload' -storepass:env MOVIELOG_SETUP_KEY_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'keytool failed to create the keystore.' }
    $encoded = -join ($plain.ToCharArray() | ForEach-Object { '\u{0:x4}' -f [int]$_ })
    $contents = "storeFile=upload-keystore.jks`nstorePassword=$encoded`nkeyPassword=$encoded`nkeyAlias=upload`n"
    $stream = [IO.File]::Open($props, [IO.FileMode]::CreateNew)
    try {
        $bytes = [Text.Encoding]::ASCII.GetBytes($contents)
        $stream.Write($bytes, 0, $bytes.Length)
    } finally { $stream.Dispose() }
} finally {
    Remove-Item Env:MOVIELOG_SETUP_KEY_PASSWORD -ErrorAction SilentlyContinue
    $password.Dispose()
    $confirmation.Dispose()
    $plain = $null
    $confirm = $null
}