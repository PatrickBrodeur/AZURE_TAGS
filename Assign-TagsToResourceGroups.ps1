<#
.SYNOPSIS
    Assigns Azure tags to resource groups and their resources from a CSV file.

.DESCRIPTION
    This script provides functions to:
    1. Assign tags to Azure Resource Groups by reading from a CSV file
    2. Apply Resource Group tags to individual resources within those groups

.NOTES
    Author: Azure Automation Team
    Date: 2026-02-06
    Prerequisites: 
    - Azure PowerShell Module (Az.Accounts, Az.Resources)
    - Azure subscription access
    - CSV file with ResourceGroupName and tag columns

.EXAMPLE
    New-TagsToResourceGroupsAssignment -FileName "Test-Tag-List.csv"
    Add-TagsToResources -ResourceGroupName "my-rg" -TagsToAdd @{Environment="Prod"; Owner="Team"}
#>

# Authentication - Connect to Azure with current context
Connect-AzAccount

<#
.FUNCTION New-TagsToResourceGroupsAssignment
.SYNOPSIS
    Imports tags from CSV and applies them to Azure Resource Groups.

.DESCRIPTION
    Reads a CSV file containing ResourceGroupName and tag columns.
    Assigns all non-empty tag values to the corresponding Resource Groups.

.PARAMETER FileName
    Name of the CSV file containing Resource Group names and tags.
    Expected format: ResourceGroupName, Tag1, Tag2, etc.
    Located in the current script directory.
#>
function New-TagsToResourceGroupsAssignment {
    param (
        [Parameter(Mandatory = $true, HelpMessage = "CSV file name containing resource groups and tags")]
        [string]$FileName
    )

    
    # Import CSV data containing Resource Groups and their tags
    $RGListWithTags = Import-Csv -Path ".\$FileName"

    # Process each Resource Group
    ForEach ($RG in $RGListWithTags) {
        $ResourceGroupName = $RG.ResourceGroupName
        $Tags = @{}

        # Extract all tag key-value pairs, excluding the ResourceGroupName column and empty values
        ForEach ($Column in $RG.PSObject.Properties) {
            if ($Column.Name -ne "ResourceGroupName" -and $Column.Value -ne "") {
                $Tags[$Column.Name] = $Column.Value
            }
        }

        # Apply tags to the Azure Resource Group
        Set-AzResourceGroup -Name $ResourceGroupName -Tag $Tags
        Write-Host "✓ Tags assigned to Resource Group: $ResourceGroupName" -ForegroundColor Green
    }

}

New-TagsToResourceGroupsAssignment -FileName "Test-Tag-List.csv"

######







<#
.FUNCTION Add-TagsToResources
.SYNOPSIS
    Applies tags from a Resource Group to all resources within that group.

.DESCRIPTION
    Retrieves all resources in a specified Resource Group and applies
    the provided tags to each resource. Overwrites existing resource tags with new values.

.PARAMETER ResourceGroupName
    The name of the Azure Resource Group containing the resources to tag.

.PARAMETER TagsToAdd
    A hashtable of tag key-value pairs to apply to the resources.
    Example: @{Environment="Production"; Owner="TeamA"}
#>
function Add-TagsToResources {
    param (
        [Parameter(Mandatory = $true, HelpMessage = "Name of the Resource Group")]
        [string]$ResourceGroupName,
        
        [Parameter(Mandatory = $true, HelpMessage = "Hashtable of tags to apply")]
        [hashtable]$TagsToAdd
    )

    # Retrieve all resources in the specified Resource Group
    $Resources = Get-AzResource -ResourceGroupName $ResourceGroupName

    # Apply tags to each resource
    ForEach ($Resource in $Resources) {
        Set-AzResource -ResourceId $Resource.ResourceId -Tag $TagsToAdd -Force
        Write-Host "✓ Tags added to Resource: $($Resource.Name) in Resource Group: $ResourceGroupName" -ForegroundColor Green
    }
}

# ======================================================================
# EXAMPLE: Apply tags to resources in a specific Resource Group
# ======================================================================
# Scenario: Apply tags from Resource Group to all resources within it

# Step 1: Retrieve the tags assigned to the Resource Group
$RGTagsList = Get-AzResourceGroup -ResourceGroupName "jrv_boomiatom_test" | Select-Object -ExpandProperty Tags

# Step 2: Apply these tags to all resources in the Resource Group
Add-TagsToResources -ResourceGroupName "jrv_boomiatom_test" -TagsToAdd $RGTagsList 