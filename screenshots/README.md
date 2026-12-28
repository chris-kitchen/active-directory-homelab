# Homelab screenshots

These screenshots document my original Windows Server 2022 lab. The accounts shown differ from the fictional records in the sample CSV published with the revised script.

## Directory structure and access

- **Organizational units.** Active Directory Users and Computers shows Finance, Human Resources, IT, and Sales under `Employees`.
- **Security groups.** I used `Get-ADGroup` to confirm that all four departmental groups are global security groups.

## Account verification

- **Account placement.** Daniel Cooper’s account is disabled, located in the Finance OU, and a member of `Finance-Staff`.
- **Bulk validation.** I checked names and departments in Active Directory. When I reran the import, the script skipped four existing usernames.
- **Group membership.** I used `Get-ADGroupMember` in a PowerShell loop to list six users across four staff groups.

## Group Policy

- **Sales restrictions.** Group Policy Management shows the Control Panel and PC settings restriction enabled for the Sales OU. Workstation enforcement still needs testing.
