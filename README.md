# Active Directory homelab

I built a Windows Server 2022 domain in VirtualBox to practice employee onboarding. I used PowerShell to turn a CSV of fictional employees into user accounts and assign each person to a departmental security group.

I ran the import again to check for duplicates. The script skipped existing accounts, and I verified group memberships in Active Directory across four departments.

## How onboarding works

I configured Active Directory Domain Services and DNS on `DC01`, the domain controller for `corp.example.test`. I created a separate organizational unit (OU) for each department under `Employees` and a security group for each department’s staff.

My original PowerShell script reads employee records from `employees.csv`. It checks whether the username already exists, uses the department to select the OU and security group, and reports errors during provisioning. The published version uses a fictional sample CSV and retrieves domain information dynamically.

The OU and group serve different purposes. For a Sales employee, the OU determines which departmental policies apply. The `Sales-Staff` group lets me assign permissions to the department as a whole.

## Automation files

| File | Purpose |
| --- | --- |
| [Create-Users.ps1](Create-Users.ps1) | CSV-driven user provisioning, department mapping, OU and group validation, duplicate checks, and error handling. |
| [employees-sample.csv](employees-sample.csv) | Fictional input records with FirstName, LastName, Username, and Department columns. |

The script imports the Active Directory module, discovers the domain's distinguished name and DNS name, and locates the sample CSV relative to the script. For each employee, it validates the department mapping, security group, and OU; skips existing usernames; creates a disabled user account; and assigns group membership. It reports success or a warning for each record.

### Lab prerequisites and usage

- A Windows Server Active Directory lab with the ActiveDirectory PowerShell module and appropriately delegated permissions.
- An Employees OU at the domain root containing IT, Finance, Sales, and Human Resources child OUs.
- Existing IT-Staff, Finance-Staff, Sales-Staff, and HR-Staff security groups mapped to those departments.
- The script and sample CSV stored together in the same folder.

Review the sample records and target domain before running the script. In an isolated lab only, open PowerShell in the repository folder and run:

```powershell
.\Create-Users.ps1
```

The script makes real directory changes, so it should not be executed against a production domain. New accounts are disabled; enabling them and setting passwords are separate onboarding steps.

### Testing status and limitations

- The original lab script was tested for account creation, department group assignment, and skipping existing accounts on a second run.
- The revised portfolio script and fictional CSV are published for demonstration. The sample CSV import was verified, and an earlier revision passed a syntax check; the final revised script has not yet been tested end to end against Active Directory.
- If account creation succeeds but group assignment fails, the user may remain in AD without the intended group. A subsequent run skips existing users, so manual remediation may be needed.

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

## Lab screenshots

These [screenshots](screenshots/) show the original lab accounts. Expand each section to see the results.

<details>
<summary>Directory structure</summary>

Four departmental OUs sit under Employees in Active Directory Users and Computers.

![Directory structure](screenshots/Organizational-Unit-Structure.png)

</details>

<details>
<summary>Departmental security groups</summary>

Get-ADGroup shows that each staff group is a global security group.

![Departmental security groups](screenshots/Department-Security-Groups.png)

</details>

<details>
<summary>Finance account verification</summary>

Daniel Cooper’s account is disabled, located in the Finance OU, and a member of Finance-Staff.

![Finance account verification](screenshots/Automated-User-Provisioning.png)

</details>

<details>
<summary>Duplicate prevention</summary>

PowerShell lists user attributes and shows four existing usernames skipped on a second import.

![Duplicate prevention](screenshots/Bulk-User-Provisioning-Validation.png)

</details>

<details>
<summary>Group membership checks</summary>

A PowerShell loop lists six users across the four departmental groups.

![Group membership checks](screenshots/Security-Group-Memberships.png)

</details>

<details>
<summary>Sales Group Policy</summary>

The Control Panel restriction is enabled in Group Policy Management. Workstation testing is pending.

![Sales Group Policy](screenshots/Sales-Group-Policy.png)

</details>
