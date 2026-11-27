# Test Account setup

The following is setup instructions for the execution of an Attended CIS Assessment. To setup a test account, the following
permissions are required.

### Required Test User Permissions

- Global Reader
- Reports Reader
- Security Reader
- Teams Reader
- SharePoint Administrator
- Exchange Administrator
- Fabric Administrator
- InTune Administrator / Intune Read Only Operator
- View-Only Organization Management
- Graph Data Connect Administrator
- Privileged Role Administrator \[1\]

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


### Grant Access to Admin Consent Workflow
An annoying issue with mordern CIS testing is the incessant blocking of powershell tools by Entra. There are a couple ways
to get around this issue:
- Make the test account a Global Admin. Quite risky.
- Request Admin Consent for every single Entra block. Wastes a ton of time, annoys the admin.
- Add the test account to the Admin Consent workflow.

The most convenient choice is to add the test user to consent workflow, so we do that. Once permissions are configured,
make sure that Role admin has access to Application Consent Workflow:
- Go to [https://entra.microsoft.com](https://entra.microsoft.com)
- Select `Enterprise Apps` in the navigation bar 
- `Consent and Permissions` in the sidebar
- Select `Admin Consent Settings`
- select `Users (Preview)`
- Search for the Test account user.
- Add Test User to Admin Consent reviewers.
