
### MGGraph App Permissions:
- Application.read.all
- Directory.Read.All
- Policy.Read.All
- AuditLog.Read.All
- AccessReview.Read.All
- RoleManagement.Read.Directory
- UserAuthenticationMethod.Read.All
- OrgSettings-Forms.Read.All
- OrgSettings-AppsAndServices.Read.All
- DeviceManagementConfiguration.Read.All
- DeviceManagementManagedDevices.Read.All
- DeviceManagementServiceConfig.Read.All
- OnPremDirectorySynchronization.Read.All




# 2. Generate Certificate for unattended execution


You can generate a self-signed certificate using OpenSSL on Linux and upload the public certificate to Microsoft Entra ID for unattended Microsoft Graph authentication.
1. Generate the private key
Run the following on your Linux machine:
openssl genpkey \
  -algorithm RSA \
  -out graph-private.key \
  -pkeyopt rsa_keygen_bits:2048


This creates graph-private.key, which contains your private key.

Secure the file:
chmod 600 graph-private.key


2. Generate a self-signed certificate
Create a certificate valid for 365 days:
openssl req \
  -new \
  -x509 \
  -sha256 \
  -days 365 \
  -key graph-private.key \
  -out graph-public.crt \
  -subj "/CN=MicrosoftGraph-Compliance-Audit"


This creates graph-public.crt, containing the public certificate.
3. Convert the certificate to CER format
Microsoft Entra ID accepts public X.509 certificates.

Convert the certificate to DER-encoded .cer format:
openssl x509 \
  -in graph-public.crt \
  -outform DER \
  -out graph-public.cer


Upload only graph-public.cer to Microsoft Entra ID.

Navigate to:

Microsoft Entra admin center → App registrations → Your application → Certificates & secrets → Certificates → Upload certificate
4. Create a PFX certificate for PowerShell
If you intend to use the Microsoft Graph PowerShell SDK with certificate-based authentication, create a password-protected PFX containing the certificate and private key:
openssl pkcs12 \
  -export \
  -out graph-auth.pfx \
  -inkey graph-private.key \
  -in graph-public.crt \
  -name "MicrosoftGraph-Compliance-Audit"


OpenSSL will prompt you to set an export password.

Your files will now be:
File	Purpose	Upload to Entra ID?
graph-private.key	Private RSA key	No
graph-public.crt	Public certificate (PEM)	No
graph-public.cer	Public certificate (DER)	Yes
graph-auth.pfx	Certificate and private key	No

Keep the .key and .pfx files secure.
5. Retrieve the certificate thumbprint
To get the SHA-1 thumbprint used to identify the certificate:
openssl x509 \
  -in graph-public.crt \
  -noout \
  -fingerprint \
  -sha1


Example output:
sha1 Fingerprint=AA:BB:CC:DD:EE:FF:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE


Remove the colons to obtain the thumbprint:
openssl x509 \
  -in graph-public.crt \
  -noout \
  -fingerprint \
  -sha1 |
  cut -d= -f2 |
  tr -d ':'


6. Authenticate to Microsoft Graph from Linux
On Linux, using the PFX certificate directly is usually more convenient than using a certificate thumbprint.

Install the Microsoft Graph authentication module in PowerShell:
Install-Module Microsoft.Graph.Authentication `
    -RequiredVersion '2.25.0' `
    -Scope CurrentUser


Then authenticate:
$TenantId = '<TENANT-ID>'
$ClientId = '<CLIENT-ID>'
$PfxPath = '/secure/path/graph-auth.pfx'

# Prompt for the PFX password (suitable for initial testing)
$PfxPassword = Read-Host 'PFX Password' -AsSecureString

$Certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    $PfxPath,
    $PfxPassword
)

Connect-MgGraph `
    -TenantId $TenantId `
    -ClientId $ClientId `
    -Certificate $Certificate `
    -NoWelcome

Get-MgContext |
    Select-Object TenantId, ClientId, AuthType


Expected authentication type:
AuthType : AppOnly


For fully unattended execution, retrieve the PFX password from a secure secrets manager rather than using Read-Host or hardcoding it.
7. Update your compliance script for Linux
Your existing script uses:
-CertificateThumbprint $CertificateThumbprint


That parameter relies on the certificate being available in an accessible certificate store.

For Linux, change the authentication to use a loaded certificate object:
$Certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    $CertificatePath,
    $CertificatePassword
)

Connect-MgGraph `
    -TenantId $TenantId `
    -ClientId $ClientId `
    -Certificate $Certificate `
    -NoWelcome


You can also replace the CertificateThumbprint parameter with CertificatePath and securely supply the certificate password.

Recommendation: For your Linux-based unattended Microsoft Graph compliance scripts, use one dedicated Entra ID application registration, a protected certificate/PFX, and the minimum required Graph application permissions. This lets you reuse the same authentication configuration across your audit checks.

