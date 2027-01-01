# Creates a Play Store upload keystore OUTSIDE the git repository.
# Never prints passwords. Never writes inside the repo directory.
param(
    [string]$OutDir = (Join-Path $HOME "reelvani-secrets"),
    [string]$Alias = "reelvani-upload"
)

$ErrorActionPreference = "Stop"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$ResolvedOut = (Resolve-Path $OutDir).Path

if ($ResolvedOut.StartsWith($RepoRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to create keystore inside the git repository. Pass -OutDir outside $RepoRoot."
}

$KeystorePath = Join-Path $ResolvedOut "reelvani-upload.jks"
if (Test-Path $KeystorePath) {
    throw "Keystore already exists at $KeystorePath. Refusing to overwrite."
}

$StoreSecure = Read-Host -Prompt "Enter keystore password (hidden)" -AsSecureString
$KeySecure = Read-Host -Prompt "Enter key password (hidden, press Enter to reuse store password)" -AsSecureString
$StoreBstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($StoreSecure)
$KeyBstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($KeySecure)
try {
    $env:RV_STORE_PASS = [Runtime.InteropServices.Marshal]::PtrToStringAuto($StoreBstr)
    $keyPass = [Runtime.InteropServices.Marshal]::PtrToStringAuto($KeyBstr)
    $env:RV_KEY_PASS = if ([string]::IsNullOrEmpty($keyPass)) { $env:RV_STORE_PASS } else { $keyPass }

    & keytool -genkeypair `
        -v `
        -storetype PKCS12 `
        -keystore $KeystorePath `
        -storepass:env RV_STORE_PASS `
        -keypass:env RV_KEY_PASS `
        -alias $Alias `
        -keyalg RSA `
        -keysize 2048 `
        -validity 10000 `
        -dname "CN=ReelVani, O=Gajera Innovations, C=IN"

    if ($LASTEXITCODE -ne 0) {
        throw "keytool failed with exit code $LASTEXITCODE"
    }
    Write-Output "Created keystore at: $KeystorePath"
    Write-Output "Alias: $Alias"
    Write-Output "Next: copy apps/mobile/android/key.properties.example to apps/mobile/android/key.properties and fill in values privately."
    Write-Output "Back up this file + alias + passwords in at least two separate encrypted locations."
}
finally {
    Remove-Item Env:RV_STORE_PASS -ErrorAction SilentlyContinue
    Remove-Item Env:RV_KEY_PASS -ErrorAction SilentlyContinue
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($StoreBstr)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($KeyBstr)
}
