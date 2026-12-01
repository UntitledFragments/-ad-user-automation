# Import Active Directory module
Import-Module ActiveDirectory

# Load users from CSV file
$UsersList = Import-Csv -Path ".\users.csv"

# Get current AD domain DNS root
$Domain = (Get-ADDomain).DNSRoot

# Set temporary initial password
$DefaultPassword = ConvertTo-SecureString "Start123!@#" -AsPlainText -Force

foreach ($User in $UsersList) {
    $FirstLetter = $User.FirstName.Substring(0,1).ToLower()
    $LastNameClean = $User.LastName.ToLower()
    $SamAccountName = "$FirstLetter$LastNameClean"

    $FullName = "$($User.FirstName) $($User.LastName)"
    $UserPrincipalName = "$SamAccountName@$Domain"

    if (Get-ADUser -Filter "SamAccountName -eq '$SamAccountName'") {
        Write-Warning "User $FullName ($SamAccountName) already exists! Skipping."
    }
    else {
        try {
            New-ADUser `
                -Name $FullName `
                -GivenName $User.FirstName `
                -Surname $User.LastName `
                -SamAccountName $SamAccountName `
                -UserPrincipalName $UserPrincipalName `
                -Department $User.Department `
                -Title $User.JobTitle `
                -AccountPassword $DefaultPassword `
                -Enabled $true `
                -ChangePasswordAtLogon $true `
                -ErrorAction Stop

            Write-Output "[SUCCESS] Created user: $FullName ($SamAccountName)"
        }
        catch {
            Write-Error "[ERROR] Failed to create user $FullName. Reason: $_"
        }
    }
}