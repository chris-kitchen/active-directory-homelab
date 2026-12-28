# Active Directory homelab

I built a Windows Server 2022 domain in VirtualBox to practice employee onboarding. I used PowerShell to turn a CSV of fictional employees into user accounts and assign each person to a departmental security group.

I ran the import again to check for duplicates. The script skipped existing accounts, and I verified group memberships in Active Directory across four departments.

## How onboarding works

I configured Active Directory Domain Services and DNS on `DC01`, the domain controller for `corp.example.test`. I created a separate organizational unit (OU) for each department under `Employees` and a security group for each department’s staff.

My PowerShell script, `Create-Users.ps1`, reads employee records from `employees.csv`. It checks whether the username already exists, uses the department to select the OU and security group, and reports errors during provisioning.

The OU and group serve different purposes. For a Sales employee, the OU determines which departmental policies apply. The `Sales-Staff` group lets me assign permissions to the department as a whole.

## What I verified

I checked the directory after the import. These are four examples of the memberships I confirmed.

| Test account | Department | Verified group |
| --- | --- | --- |
| `mreed` | IT | `IT-Staff` |
| `ewilson` | Finance | `Finance-Staff` |
| `dbrown` | Sales | `Sales-Staff` |
| `jclark` | HR | `HR-Staff` |

### Checking an individual account

During an early import, the account for `mreed` had the correct department but a blank first name. I compared the CSV with the script and checked the individual Active Directory attributes. An account can exist even when a field is missing, so I included attribute checks in my validation.

These read-only examples use the Active Directory module for PowerShell in the lab.

```powershell
# Check the first name, last name, department, account status and OU.
Get-ADUser -Identity mreed -Properties Department |
    Select-Object GivenName, Surname, Department, Enabled, DistinguishedName

# Check that IT-Staff appears in the user's group memberships.
Get-ADPrincipalGroupMembership -Identity mreed |
    Select-Object -ExpandProperty Name
```

## Group Policy test in progress

I linked a Group Policy Object to the Sales OU and enabled **Prohibit access to Control Panel and PC settings**. I verified the policy configuration in Group Policy Management. The workstation test is still pending.

My next test is to sign in to the same domain-joined workstation with two test accounts. I expect the Sales user to be blocked from opening Control Panel and the IT user to retain access. I’ll compare the applied user policies with `gpresult /scope user /r` in each session and record the results.
