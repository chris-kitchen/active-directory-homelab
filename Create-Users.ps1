
<#
.SYNOPSIS
    Automates Active Directory user provisioning and group assignment.

.DESCRIPTION
    Imports employee records from a CSV file and creates user accounts
    in their corresponding departmental Organizational Units (OUs).

    Assigns users to department-specific security groups and skips
    accounts that already exist.

    Uses error handling and creates accounts in a disabled state
    for controlled onboarding.

.NOTES
    Project: Enterprise Active Directory Homelab
    Environment: Windows Server 2022
    Domain: corp.example.test
    Purpose: Educational lab and GitHub portfolio
#>

Import-Module ActiveDirectory -ErrorAction Stop

# Retrieve domain configuration
$Domain = Get-ADDomain -ErrorAction Stop
$DomainDN = $Domain.DistinguishedName
$DomainDNS = $Domain.DNSRoot

# Import employee records
$Employees = Import-Csv (Join-Path $PSScriptRoot "employees-sample.csv") -ErrorAction Stop

# Map departments to security groups
$GroupMap = @{
    "IT"              = "IT-Staff"
    "Finance"         = "Finance-Staff"
    "Sales"           = "Sales-Staff"
    "Human Resources" = "HR-Staff"
}

foreach ($Employee in $Employees) {
    try {
        $FirstName = $Employee.FirstName
        $LastName = $Employee.LastName
        $Username = $Employee.Username
        $Department = $Employee.Department
        $Group = $GroupMap[$Department]

        # Validate department mapping
        if (-not $Group) {
            Write-Warning "No group mapping found for $Department"
            continue
        }

        # Verify that the security group and OU exist
        Get-ADGroup -Identity $Group -ErrorAction Stop | Out-Null

        $OU = "OU=$Department,OU=Employees,$DomainDN"

        Get-ADOrganizationalUnit -Identity $OU -ErrorAction Stop | Out-Null

        # Skip existing user accounts
        if (Get-ADUser -Filter {SamAccountName -eq $Username} -ErrorAction Stop) {
            Write-Host "Skipping $Username - already exists"
            continue
        }

        # Define user account properties
        $UserParams = @{
            Name              = "$FirstName $LastName"
            GivenName         = $FirstName
            Surname           = $LastName
            SamAccountName    = $Username
            UserPrincipalName = "$Username@$DomainDNS"
            Department        = $Department
            Path              = $OU
            Enabled           = $false
        }

        # Create the account and assign group membership
        $NewUser = New-ADUser @UserParams -PassThru -ErrorAction Stop

        Add-ADGroupMember -Identity $Group -Members $NewUser -ErrorAction Stop

        Write-Host "Successfully created $Username and added to $Group"
    }
    catch {
        Write-Warning "Failed to process $Username - $($_.Exception.Message)"
        continue
    }
}
